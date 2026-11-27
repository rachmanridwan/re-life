#!/usr/bin/env python3
"""Local e2e for "Upgrade with proof" (M3). Same prerequisites as e2e_recompute.py.
Usage: python3 tool/e2e_proof.py <publishable-key> <local service-role JWT>"""
import datetime, json, sys, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
ANON, SERVICE = sys.argv[1], sys.argv[2]
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"


def call(method, path, body=None, token=None, key=ANON):
    h = {"apikey": key, "content-type": "application/json", "authorization": f"Bearer {token or key}"}
    req = urllib.request.Request(BASE + path, data=None if body is None else json.dumps(body).encode(), method=method, headers=h)
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read()
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        raw = e.read()
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, raw.decode()


failed = False


def check(name, cond):
    global failed
    print(("PASS " if cond else "FAIL ") + name)
    failed = failed or not cond


def user():
    _, a = call("POST", "/auth/v1/signup", {"email": f"e2e-{uuid.uuid4().hex[:8]}@example.com", "password": "correct-horse-battery"})
    tok, uid = a["access_token"], a["user"]["id"]
    call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta"}, tok)
    call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok)
    call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "x"}, tok)
    return tok, uid


tok, uid = user()
tok2, uid2 = user()
base = datetime.datetime.now(datetime.timezone.utc).replace(hour=2, minute=0, second=0, microsecond=0) - datetime.timedelta(days=3)
iso = lambda d: d.isoformat()
pt = lambda i, d, mins, wt, manual=False, dist=5000: {"uuid": i, "type": "WORKOUT", "value": None, "unit": None, "date_from": iso(d), "date_to": iso(d + datetime.timedelta(minutes=mins)),
                                                       "source_id": WATCH, "recording_method": "manual" if manual else "automatic", "workout": {"type": wt, "distance_m": dist}}
points = [
    pt("sensor1", base, 40, "RUNNING"),
    pt("typed1", base + datetime.timedelta(days=1), 60, "TRADITIONAL_STRENGTH_TRAINING", True),
    pt("typed2", base + datetime.timedelta(days=1, hours=8), 60, "YOGA", True),
    pt("fast", base + datetime.timedelta(days=2), 10, "RUNNING", True, dist=9000),  # typed AND implausible pace -> held
    pt("dup", base + datetime.timedelta(minutes=5), 30, "RUNNING", True),  # typed copy of the sensor run -> merged away
]
st, r = call("POST", "/functions/v1/ingest", {"points": points, "final": True}, tok)
check("ingest ok", st == 200 and r["stored"] == 5)
_, evs = call("GET", "/rest/v1/events?select=id,external_id,tier,hold_reason", token=tok)
by = {e["external_id"]: e for e in evs}


def attach(token, event_id, url="https://github.com/jexa/api/pull/212"):
    return call("POST", "/functions/v1/attach-proof", {"event_id": event_id, "url": url}, token)


def xp(skill):
    _, r = call("GET", f"/rest/v1/user_skills?skill_id=eq.{skill}&select=total_xp,verified_xp", token=tok)
    return r[0]["total_xp"] if r else 0


check("self-reported strength earns nothing", xp("strength") == 0)
st, r = attach(tok2, by["typed1"]["id"])
check("another user cannot upgrade my event (looks like not found)", st == 404)
st, r = attach(tok, by["sensor1"]["id"])
check("a sensor event cannot be upgraded", st == 409 and r["error"] == "not_self_reported")
st, r = attach(tok, by["fast"]["id"])
check("a held event cannot be upgraded", st == 409 and r["error"] == "held")
st, r = attach(tok, by["dup"]["id"])
check("a merged-away duplicate cannot be upgraded", st == 409 and r["error"] == "merged")
for bad in ["http://example.com/a", "https://127.0.0.1/x", "javascript:alert(1)", ""]:
    st, r = attach(tok, by["typed1"]["id"], bad)
    check(f"bad link refused: {bad!r}", st == 400)
st, r = call("POST", "/functions/v1/attach-proof", {"event_id": by["typed1"]["id"], "url": "https://github.com/x"})
check("no token, no upgrade", st == 401)

st, r = attach(tok, by["typed1"]["id"])
check("the owner can upgrade a self-reported event to tier B", st == 200 and r["tier"] == "B" and r["projected"] is True)
_, e = call("GET", f"/rest/v1/events?id=eq.{by['typed1']['id']}&select=tier,proof_ref", token=tok)
check("tier B with the proof link stored", e[0]["tier"] == "B" and e[0]["proof_ref"].startswith("https://github.com"))
check("proof in review earns half XP (60 min x 0.5 = 30)", abs(xp("strength") - 30) < 1e-6)
_, q = call("GET", "/rest/v1/review_queue?select=item_type,status", token=tok)
check("it is in the review queue, pending", q == [{"item_type": "event_proof", "status": "pending"}])
st, r = attach(tok, by["typed1"]["id"])
check("upgrading twice is refused", st == 409)
st, _ = call("POST", "/rest/v1/review_queue", {"user_id": uid, "item_type": "event_proof", "item_id": by["typed2"]["id"], "status": "approved"}, tok)
check("a user cannot write the review queue", st in (401, 403))
st, _ = call("PATCH", f"/rest/v1/events?id=eq.{by['typed2']['id']}", {"tier": "S"}, tok)
_, e2 = call("GET", f"/rest/v1/events?id=eq.{by['typed2']['id']}&select=tier", token=tok)
check("a user cannot change a tier directly", e2[0]["tier"] == "C")
sys.exit(1 if failed else 0)
