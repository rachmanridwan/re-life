#!/usr/bin/env python3
"""Local end-to-end check of the `ingest` Edge Function (acceptance for M1).

Needs `supabase start` (with auth + edge-runtime) and `supabase functions serve`.
Uses only the local publishable key printed by `supabase status`. Never run against cloud.
Usage: python3 tool/e2e_ingest.py <publishable-key>
"""
import json, sys, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
KEY = sys.argv[1]
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"


def call(method, path, body=None, token=None, prefer=None):
    h = {"apikey": KEY, "content-type": "application/json"}
    if token:
        h["authorization"] = f"Bearer {token}"
    if prefer:
        h["prefer"] = prefer
    req = urllib.request.Request(BASE + path, data=None if body is None else json.dumps(body).encode(), method=method, headers=h)
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read()
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        raw = e.read()
        return e.code, (json.loads(raw) if raw else None)


def check(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond:
        check.failed = True


check.failed = False

email = f"e2e-{uuid.uuid4().hex[:8]}@example.com"
st, auth = call("POST", "/auth/v1/signup", {"email": email, "password": "correct-horse-battery"})
tok, uid = auth["access_token"], auth["user"]["id"]
check("sign up returns a session", st == 200 and bool(tok))

call("POST", "/rest/v1/profiles", {"id": uid, "display_name": "E2E", "tz": "Asia/Jakarta"}, tok)


def pt(uid_, type_, f, t, **kw):
    d = {"uuid": uid_, "type": type_, "value": None, "unit": None, "date_from": f, "date_to": t, "source_id": WATCH, "recording_method": "automatic"}
    d.update(kw)
    return d


run = {"type": "RUNNING", "distance_m": 7000, "avg_hr": 150}
points = [
    pt("w1", "WORKOUT", "2026-11-20T00:00:00Z", "2026-11-20T00:45:00Z", workout=run),
    pt("manual1", "WORKOUT", "2026-11-21T00:00:00Z", "2026-11-21T00:30:00Z", workout={"type": "RUNNING", "distance_m": 5000}, recording_method="manual"),
    pt("thirdparty1", "WORKOUT", "2026-11-22T00:00:00Z", "2026-11-22T00:30:00Z", workout=run, source_id="com.example.sketchy"),
    pt("fast1", "WORKOUT", "2026-11-23T00:00:00Z", "2026-11-23T00:20:00Z", workout={"type": "RUNNING", "distance_m": 8000}),
]

st, r = call("POST", "/functions/v1/ingest", {"points": points}, tok)
check("ingest refused without a healthkit source", st == 409 and r["error"] == "source_not_connected")

st, src = call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok, "return=representation")
check("client can create its healthkit source", st == 201)
st, r = call("POST", "/functions/v1/ingest", {"points": points}, tok)
check("ingest refused without consent", st == 403 and r["error"] == "consent_required")

st, _ = call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "2026-11-27"}, tok)
check("client can record consent", st == 201)
st, r = call("POST", "/functions/v1/ingest", {"points": points}, tok)
check("ingest accepts the batch", st == 200 and r["stored"] == 4)

st, ev = call("GET", "/rest/v1/events?select=external_id,tier,hold_reason,was_user_entered,activity&order=start_at", token=tok)
by = {e["external_id"]: e for e in ev}
check("watch workout is tier S", by["w1"]["tier"] == "S" and by["w1"]["activity"] == "running")
check("manual entry lands as tier C (acceptance)", by["manual1"]["tier"] == "C" and by["manual1"]["was_user_entered"] is True)
check("non-whitelisted source lands as tier C", by["thirdparty1"]["tier"] == "C")
check("impossible pace is held", by["fast1"]["hold_reason"] == "running_pace")

# Second source reports the same run (Strava-style duplicate from another upload): merged.
dup = pt("w1-dup", "WORKOUT", "2026-11-20T00:01:00Z", "2026-11-20T00:46:00Z", workout=run)
st, r = call("POST", "/functions/v1/ingest", {"points": [dup]}, tok)
check("duplicate of a stored workout is merged (acceptance)", st == 200 and r["merged"] == 1)
st, links = call("GET", "/rest/v1/event_links?select=event_id,merged_into_event_id", token=tok)
check("link row exists", len(links) == 1)

st, r = call("POST", "/functions/v1/ingest", {"points": points}, tok)
check("re-uploading the same batch stores nothing new", st == 200 and r["stored"] == 0)

# Clients can never forge events.
st, _ = call("POST", "/rest/v1/events", {"user_id": uid, "source_id": src[0]["id"], "external_id": "forged", "kind": "workout", "start_at": "2026-11-24T00:00:00Z", "end_at": "2026-11-24T01:00:00Z", "tier": "S"}, tok)
check("direct insert of an event is refused", st in (401, 403))

# Per-source disconnect deletes that source's events.
st, _ = call("DELETE", f"/rest/v1/sources?id=eq.{src[0]['id']}", token=tok)
st, ev = call("GET", "/rest/v1/events?select=id", token=tok)
check("disconnecting the source deletes its events", ev == [])

sys.exit(1 if check.failed else 0)
