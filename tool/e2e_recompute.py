#!/usr/bin/env python3
"""Local end-to-end check of the M2 engine through Postgres + the `recompute` Edge Function.

Needs `supabase start` (auth + edge-runtime + rest) and `supabase functions serve`.
Local only: uses the well-known local demo keys. Never run against a cloud project.
Usage: python3 tool/e2e_recompute.py <publishable-key> <local service-role JWT>
"""
import datetime, json, sys, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
ANON, SERVICE = sys.argv[1], sys.argv[2]
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"


def call(method, path, body=None, token=None, key=ANON, prefer=None):
    h = {"apikey": key, "content-type": "application/json"}
    h["authorization"] = f"Bearer {token or key}"
    if prefer:
        h["prefer"] = prefer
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


def admin(method, path, body=None, prefer=None):
    return call(method, path, body, token=SERVICE, key=SERVICE, prefer=prefer)


failed = False


def check(name, cond):
    global failed
    print(("PASS " if cond else "FAIL ") + name)
    failed = failed or not cond


email = f"e2e-{uuid.uuid4().hex[:8]}@example.com"
_, auth = call("POST", "/auth/v1/signup", {"email": email, "password": "correct-horse-battery"})
tok, uid = auth["access_token"], auth["user"]["id"]
call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "birth_year": 1996}, tok)
call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok)
call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "x"}, tok)

today = datetime.datetime.now(datetime.timezone.utc).replace(hour=1, minute=0, second=0, microsecond=0)
points = []
for i in range(1, 46):  # 45 days of 40 min runs, 7 km each (5:43/km: plausible)
    d = today - datetime.timedelta(days=i)
    points.append({"uuid": f"run{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": d.isoformat(), "date_to": (d + datetime.timedelta(minutes=40)).isoformat(),
                   "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 7000}})
d = today - datetime.timedelta(days=3, hours=-5)
points.append({"uuid": "typed1", "type": "WORKOUT", "value": None, "unit": None, "date_from": d.isoformat(), "date_to": (d + datetime.timedelta(minutes=120)).isoformat(),
               "source_id": WATCH, "recording_method": "manual", "workout": {"type": "BIKING", "distance_m": 20000}})
st, r = call("POST", "/functions/v1/ingest", {"points": points, "final": True}, tok)
check("ingest stored the batch", st == 200 and r["stored"] == 46)
check("the final batch refreshed the projection (PRD 8.4)", r["projected"] is True)
_, early = admin("GET", f"/rest/v1/user_skills?user_id=eq.{uid}&skill_id=eq.running")
check("skills are filled right after ingest, without an explicit recompute", len(early) == 1 and early[0]["total_xp"] > 1000)
st, r = call("POST", "/functions/v1/ingest", {"points": [], "final": True}, tok)
check("an empty final call just refreshes", st == 200 and r["stored"] == 0 and r["projected"] is True)
st, r = call("POST", "/functions/v1/ingest", {"points": []}, tok)
check("an empty non-final call is refused", st == 400)


def recompute(mode="user", **kw):
    return call("POST", "/functions/v1/recompute", {"mode": mode, "user_id": uid, **kw}, key=SERVICE)


def rows(table, query=""):
    return admin("GET", f"/rest/v1/{table}?user_id=eq.{uid}{query}")[1]


# ---- access control ---------------------------------------------------------------------------------
st, _ = call("POST", "/functions/v1/recompute", {"mode": "user", "user_id": uid}, tok)
check("a normal user cannot trigger recompute", st == 403)
st, _ = call("POST", "/rest/v1/rpc/apply_projection", {"p_user": uid, "p_payload": {}}, tok)
check("a normal user cannot call apply_projection", st in (401, 403))
st, _ = call("POST", "/rest/v1/capability_signals", {"user_id": uid, "attr": "AGI", "kind": "x", "value": 1, "percentile": 99, "measured_at": "2026-11-01T00:00:00Z"}, tok)
check("a user cannot write their own capability signal", st in (401, 403))
st, _ = call("POST", "/rest/v1/xp_ledger", {"user_id": uid, "skill_id": "running", "day": "2026-11-01", "rules_version": 1, "raw_xp": 1, "eff_xp": 1, "awarded_xp": 1, "ghost_xp": 0, "tier": "S", "counts_to_attr": True}, tok)
check("a user cannot write the ledger", st in (401, 403))

# ---- recompute -----------------------------------------------------------------------------------------
st, r = recompute()
check("recompute runs for the user", st == 200 and r["users"] == 1 and r["failed"] == 0)
skills = {s["skill_id"]: s for s in rows("user_skills")}
check("running skill got XP and a level", skills["running"]["total_xp"] > 1000 and skills["running"]["level"] >= 10)
check("the typed (tier C) cycling workout earned nothing, only ghost XP", "cycling" not in skills or skills["cycling"]["total_xp"] == 0)
ledger = rows("xp_ledger", "&tier=eq.C")
check("tier C ledger row is zero with ghost XP", len(ledger) == 1 and ledger[0]["eff_xp"] == 0 and ledger[0]["awarded_xp"] == 0 and ledger[0]["ghost_xp"] == 120 and ledger[0]["counts_to_attr"] is False)
char = rows("character")[0]
check("character XP equals skill XP", abs(char["total_xp"] - sum(s["total_xp"] for s in skills.values())) < 1e-6)
snap = {s["attr"]: s for s in rows("attribute_snapshots", "&order=date.desc&limit=6")}
check("six attribute snapshots for the latest day", len(snap) == 6)
check("AGI is unrated without a capability signal", snap["AGI"]["reason"]["unrated"] is True)
check("explainable: AGI cites event ids", len(snap["AGI"]["reason"]["contributing"][0]["events"]) > 0)
before = {a: s["raw"] for a, s in snap.items()}

# ---- a capability signal makes AGI rated and traceable ----------------------------------------------------
_, sig = admin("POST", "/rest/v1/capability_signals", {"user_id": uid, "attr": "AGI", "kind": "vo2max", "value": 45, "percentile": 60, "measured_at": (today - datetime.timedelta(days=2)).isoformat()}, prefer="return=representation")
recompute()
agi = {s["attr"]: s for s in rows("attribute_snapshots", "&order=date.desc&limit=6")}["AGI"]
check("AGI rises by 99 * w_cap * 0.6 and cites the signal", abs(agi["raw"] - before["AGI"] - 99 * 0.5 * 0.6) < 1e-6 and agi["reason"]["capability"]["signal_id"] == sig[0]["id"])
v1_agi = agi["raw"]

# ---- rules v2: change a weight, recompute everyone (acceptance) ------------------------------------------
_, v1 = admin("GET", "/rest/v1/rules?version=eq.1&select=json")
v2 = json.loads(json.dumps(v1[0]["json"]))
v2["version"] = 2
v2["skill_attribute_weights"]["running"] = {"STR": 0.3, "AGI": 0.5, "VIT": 0.2}
st, _ = admin("POST", "/rest/v1/rules", {"version": 2, "json": v2, "active_from": "2026-01-01T00:00:00Z"})
check("rules v2 inserted (test only)", st == 201)
st, r = recompute("all")
check("recompute all uses the new version", st == 200 and r["rules_version"] == 2 and r["users"] >= 1)
agi2 = {s["attr"]: s for s in rows("attribute_snapshots", "&order=date.desc&limit=6")}
check("changing a weight changed the attributes (AGI down, STR up)", agi2["AGI"]["raw"] < v1_agi and agi2["STR"]["raw"] > before["STR"])
check("ledger rows carry the new rules version", rows("xp_ledger", "&limit=1")[0]["rules_version"] == 2)

# an invalid rules version must never reach users
bad = json.loads(json.dumps(v2)); bad["version"] = 3; bad["skill_attribute_weights"]["running"]["AGI"] = 0.9
admin("POST", "/rest/v1/rules", {"version": 3, "json": bad, "active_from": "2026-01-02T00:00:00Z"})
st, r = recompute("all")
check("an invalid rules version is refused and nothing is rewritten", st == 500 and r["error"] == "rules_invalid_or_missing")
admin("DELETE", "/rest/v1/rules?version=in.(2,3)")
st, r = recompute("all")
check("back on v1 after removing the test versions", st == 200 and r["rules_version"] == 1)
agi3 = {s["attr"]: s for s in rows("attribute_snapshots", "&order=date.desc&limit=6")}["AGI"]
check("recompute is deterministic: v1 again gives the original AGI", abs(agi3["raw"] - v1_agi) < 1e-9)

# ---- atomic write -------------------------------------------------------------------------------------------
n_before = len(rows("xp_ledger"))
st, err = admin("POST", "/rest/v1/rpc/apply_projection", {"p_user": uid, "p_payload": {"rules_version": 1, "ledger": [{"skill_id": "no-such-skill", "day": "2026-11-01", "raw_xp": 0, "eff_xp": 0, "awarded_xp": 0, "ghost_xp": 0, "tier": "S", "counts_to_attr": False}], "skills": [], "character": {"total_xp": 0, "task_xp_today": 0, "level": 1, "rested_pool": 0, "level_floor_xp": 0, "next_level_xp": 2}, "snapshots": []}})
check("a failing projection write is refused", st >= 400)
check("and leaves the previous projection untouched (atomic)", len(rows("xp_ledger")) == n_before)
st, _ = admin("POST", "/rest/v1/xp_ledger", {"user_id": uid, "skill_id": "running", "day": "2026-11-01", "rules_version": 1, "raw_xp": 5, "eff_xp": 5, "awarded_xp": 5, "ghost_xp": 0, "tier": "C", "counts_to_attr": False})
check("the schema itself refuses credited tier C rows", st >= 400)

# ---- Inn limits come from the rules -----------------------------------------------------------------------------
def stay(a, b): return call("POST", "/rest/v1/inn_stays", {"user_id": uid, "start_date": a, "end_date": b}, tok)[0]
check("Inn stay shorter than the minimum is refused", stay("2026-02-01", "2026-02-02") == 400)
check("a valid Inn stay is accepted", stay("2026-02-01", "2026-02-10") == 201)
check("exceeding the days per rolling year is refused", stay("2026-03-01", "2026-03-25") == 400)

# ---- daily job -------------------------------------------------------------------------------------------------------
st, r = call("POST", "/functions/v1/recompute", {"mode": "daily"}, key=SERVICE)
check("daily mode recomputes users that are due", st == 200 and r["users"] >= 1 and r["remaining"] is False)
st, r = call("POST", "/functions/v1/recompute", {"mode": "daily"}, key=SERVICE)
check("and is idempotent: nobody is due the second time", st == 200 and r["users"] == 0)

sys.exit(1 if failed else 0)
