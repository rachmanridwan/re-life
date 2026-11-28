#!/usr/bin/env python3
"""Local end-to-end check of M6 (Trials, capability signals, focus sessions). Same prerequisites as e2e_m5.py.
Usage: python3 tool/e2e_m6.py <publishable-key> <local service-role JWT>"""
import datetime, json, sys, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
ANON, SERVICE = sys.argv[1], sys.argv[2]
JAKARTA = datetime.timezone(datetime.timedelta(hours=7))


def call(method, path, body=None, token=None, key=ANON, prefer=None):
    h = {"apikey": key, "content-type": "application/json", "authorization": f"Bearer {token or key}"}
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


admin = lambda m, p, b=None, prefer=None: call(m, p, b, token=SERVICE, key=SERVICE, prefer=prefer)
failed = False


def check(name, cond):
    global failed
    print(("PASS " if cond else "FAIL ") + name)
    failed = failed or not cond


def new_user(profile=None):
    _, a = call("POST", "/auth/v1/signup", {"email": f"e2e-{uuid.uuid4().hex[:8]}@example.com", "password": "correct-horse-battery"})
    tok, uid = a["access_token"], a["user"]["id"]
    call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "Tester", "birth_year": 1996, "sex_for_norms": "male", **(profile or {})}, tok)
    return tok, uid


def rows(table, uid, q=""):
    return admin("GET", f"/rest/v1/{table}?user_id=eq.{uid}{q}")[1]


def fn(name, body, tok):
    return call("POST", f"/functions/v1/{name}", body, tok)


def trial(tok, kind, **kw):
    return fn("trial", {"trial": kind, "client_id": str(uuid.uuid4()), **kw}, tok)


def focus(tok, start_min_ago, length_min, tag="study", interruptions=None, client_id=None):
    now = datetime.datetime.now(datetime.timezone.utc)
    s = now - datetime.timedelta(minutes=start_min_ago)
    e = s + datetime.timedelta(minutes=length_min)
    return fn("focus", {"client_id": client_id or str(uuid.uuid4()), "tag": tag, "planned_min": length_min, "started_at": s.isoformat(), "ended_at": e.isoformat(), "interruptions": interruptions or []}, tok)


def run_track(speed=3.3, seconds=720, every=5, drop=None):
    pts = []
    for t in range(0, seconds + 1, every):
        if drop and drop[0] < t < drop[1]:
            continue
        pts.append([t, -6.2 + speed * t / 111195.0, 106.8])
    return pts


def snap(uid, attr):
    r = admin("GET", f"/rest/v1/attribute_snapshots?user_id=eq.{uid}&attr=eq.{attr}&order=date.desc&limit=1")[1]
    return r[0] if r else None


# ---- push-up Trial ---------------------------------------------------------------------------------------------
tok, uid = new_user()
st, r = trial(tok, "pushups", value=30, duration_s=60, confidence=0.3)
check("a low-confidence push-up count is refused", st == 422 and r["reason"] == "low_confidence")
st, r = trial(tok, "pushups", value=30, duration_s=20, confidence=0.9)
check("a count over the wrong duration is refused", st == 422 and r["reason"] == "wrong_duration")
st, r = trial(tok, "pushups", value=180, duration_s=60, confidence=0.9)
check("an impossible rate is refused", st == 422 and r["reason"] == "implausible_count")
st, r = trial(tok, "pushups", value=0, duration_s=60, confidence=0.9)
check("zero reps is not a Trial", st == 422 and r["reason"] == "no_reps")
check("refusals store nothing", rows("trial_results", uid) == [] and rows("events", uid) == [] and rows("capability_signals", uid) == [])
st, r = fn("trial", {"trial": "pushups", "value": 30, "duration_s": 60, "confidence": 0.9}, tok)
check("a client id is required (retries must be safe)", st == 400)
st, r = fn("trial", {"trial": "pushups", "client_id": "nope"}, tok)
check("and it must be a uuid", st == 400)

cid = str(uuid.uuid4())
st, r = fn("trial", {"trial": "pushups", "client_id": cid, "value": 32, "duration_s": 60, "confidence": 0.9, "tier": "S", "percentile": 99}, tok)
check("a valid push-up Trial is accepted and recalculated", st == 200 and r["projected"] is True and r["result"]["value"] == 32)
check("the percentile is the server's (a 26-year-old man, 32 reps), not the client's 99", 40 < r["result"]["percentile"] < 60)
ev = rows("events", uid)
check("one verified (tier S) Trial event for calisthenics", len(ev) == 1 and ev[0]["kind"] == "trial" and ev[0]["tier"] == "S" and ev[0]["activity"] == "calisthenics")
led = [x for x in rows("xp_ledger", uid) if x["skill_id"] == "calisthenics"]
check("the Trial earned 50 XP", len(led) == 1 and abs(led[0]["raw_xp"] - 50) < 1e-6 and led[0]["counts_to_attr"] is True)
sig = rows("capability_signals", uid)
check("a STR capability signal was stored", len(sig) == 1 and sig[0]["attr"] == "STR" and sig[0]["kind"] == "pushup_trial" and abs(sig[0]["percentile"] - r["result"]["percentile"]) < 1e-9)
s = snap(uid, "STR")
check("STR is rated now (it was Unrated)", s is not None and s["reason"]["unrated"] is False and s["reason"]["capability"] is not None)

st, r2 = fn("trial", {"trial": "pushups", "client_id": cid, "value": 99, "duration_s": 60, "confidence": 0.9}, tok)
check("sending the same Trial again changes nothing", st == 200 and r2["repeated"] is True and r2["result"]["value"] == 32)
check("still one result, one event, one signal", len(rows("trial_results", uid)) == 1 and len(rows("events", uid)) == 1 and len(rows("capability_signals", uid)) == 1)
st, r = trial(tok, "pushups", value=40, duration_s=60, confidence=0.9)
check("a Trial cannot be retaken within 7 days", st == 409 and r["error"] == "cooldown" and r["days"] >= 6)

# ---- plank + the mean of two STR signals -----------------------------------------------------------------------------
st, r = trial(tok, "plank", value=1, confidence=0.9)
check("a 1-second plank is not a Trial", st == 422 and r["reason"] == "too_short")
st, r = trial(tok, "plank", value=110, confidence=0.9)
check("a 110 s plank is the 50th percentile for men", st == 200 and abs(r["result"]["percentile"] - 50) < 1e-6)
sigs = {x["kind"]: x for x in rows("capability_signals", uid)}
check("STR now has push-up and plank signals", set(sigs) == {"pushup_trial", "plank_trial"})
cap = snap(uid, "STR")["capability"]  # percentile units (0..100), aged
mean = (sigs["pushup_trial"]["percentile"] + 50) / 2
check("STR capability is the mean of the two", cap is not None and abs(cap - mean) < 0.5)

# ---- Cooper run -----------------------------------------------------------------------------------------------------
tok_c, uid_c = new_user()
st, r = trial(tok_c, "cooper", track=run_track(15))
check("a car-speed GPS track is refused", st == 422 and r["reason"] == "implausible_speed")
st, r = trial(tok_c, "cooper", track=run_track(3.3, drop=(100, 150)))
check("a 45 s GPS hole is refused", st == 422 and r["reason"] == "gps_gaps")
st, r = trial(tok_c, "cooper", track=run_track(3.3, seconds=400))
check("a short run is refused", st == 422 and r["reason"] == "wrong_duration")
st, r = trial(tok_c, "cooper", track=run_track(3.3), value=99999, vo2max=80)
res = r.get("result", {}) if st == 200 else {}
check("a valid Cooper run is accepted", st == 200)
check("the distance is measured by the server from the track, not the client", abs(res.get("value", 0) - 3.3 * 720) < 15)
check("VO2max follows (m - 504.9) / 44.73", abs(res.get("vo2max", 0) - (res.get("value", 0) - 504.9) / 44.73) < 0.1)
sig = rows("capability_signals", uid_c)
check("an AGI 'vo2max' capability signal was stored", len(sig) == 1 and sig[0]["attr"] == "AGI" and sig[0]["kind"] == "vo2max" and abs(sig[0]["value"] - res.get("vo2max", 0)) < 1e-6)
check("the Cooper event is a verified running Trial", [(e["kind"], e["tier"], e["activity"], e["quantity"]["trial"]) for e in rows("events", uid_c)] == [("trial", "S", "running", "cooper")])
check("the GPS track is not stored anywhere", set(rows("trial_results", uid_c)[0]) == {"id", "user_id", "client_id", "trial", "value", "duration_s", "vo2max", "gap_s", "percentile", "taken_at", "event_id", "signal_id"})
check("AGI is rated", snap(uid_c, "AGI")["reason"]["unrated"] is False)

# ---- focus sessions ------------------------------------------------------------------------------------------------------
tok_f, uid_f = new_user()
st, r = focus(tok_f, 100, 25, tag="gaming")
check("an unknown tag is refused", st == 422 and r["reason"] == "unknown_tag")
st, r = focus(tok_f, -30, 25)
check("a session in the future is refused", st == 422 and r["reason"] == "in_the_future")
st, r = focus(tok_f, 100, 25, interruptions=[{"at_s": 99999, "away_s": 2}])
check("an interruption outside the session is refused", st == 422 and r["reason"] == "bad_interruptions")
st, r = focus(tok_f, 600, 25)
check("a session reported hours after it ended is refused (no back-filling history)", st == 422 and r["reason"] == "too_old")
cid = str(uuid.uuid4())
st, r = focus(tok_f, 100, 25, interruptions=[{"at_s": 100, "away_s": 10}, {"at_s": 400, "away_s": 25}], client_id=cid)
check("a 25-minute session with two short interruptions is verified", st == 200 and r["session"]["verified"] is True and r["projected"] is True)
ev = rows("events", uid_f)
check("stored as a verified (tier S) focus event for the study skill", len(ev) == 1 and ev[0]["kind"] == "focus" and ev[0]["tier"] == "S" and ev[0]["activity"] == "study")
study = [x for x in rows("xp_ledger", uid_f) if x["skill_id"] == "study"]
check("it earned minute XP (time away not counted)", len(study) == 1 and 23.5 < study[0]["raw_xp"] < 25 and study[0]["tier"] == "S")
check("INT effort rose", snap(uid_f, "INT") is not None and snap(uid_f, "INT")["effort"] > 0)
st, r2 = focus(tok_f, 100, 25, client_id=cid)
check("sending it again changes nothing", st == 200 and r2["repeated"] is True and len(rows("events", uid_f)) == 1 and len(rows("focus_sessions", uid_f)) == 1)
st, r = focus(tok_f, 110, 25)
check("two sessions cannot overlap in time", st == 409 and r["error"] == "overlaps_session")

before_xp = sum(x["awarded_xp"] for x in rows("xp_ledger", uid_f) if x["counts_to_attr"])
st, r = focus(tok_f, 60, 20, tag="reading", interruptions=[{"at_s": 60, "away_s": 5}, {"at_s": 200, "away_s": 5}, {"at_s": 400, "away_s": 5}])
check("three interruptions: stored, not verified", st == 200 and r["session"]["verified"] is False and r["session"]["unverified_reason"] == "too_many_interruptions")
st, r = focus(tok_f, 30, 10, tag="writing", interruptions=[{"at_s": 60, "away_s": 31}])
check("one interruption of 30 s or more: not verified", st == 200 and r["session"]["verified"] is False and r["session"]["unverified_reason"] == "interruption_too_long")
ghost = [e for e in rows("events", uid_f) if e["tier"] == "C"]
check("unverified sessions are tier C events", len(ghost) == 2)
after_xp = sum(x["awarded_xp"] for x in rows("xp_ledger", uid_f) if x["counts_to_attr"])
check("they moved nothing: no verified XP and no attribute XP (rule 1)", abs(after_xp - before_xp) < 1e-9 and not any(x["skill_id"] in ("reading", "writing") and x["awarded_xp"] > 0 for x in rows("xp_ledger", uid_f)))

# ---- Training chapters 2 and 3 ------------------------------------------------------------------------------------------------
tok_t, uid_t = new_user()
fn("prologue", {"action": "complete"}, tok_t)
training = lambda action, chapter=None: fn("training", {"action": action, **({"chapter": chapter} if chapter else {})}, tok_t)
training("start")
st, r = training("clear", 2)
check("Prove it needs a real push-up Trial", st == 409 and r["error"] == "not_ready")
st, r = training("clear", 3)
check("Lock in needs a real focus session", st == 409 and r["error"] == "not_ready")
focus(tok_t, 50, 10, interruptions=[{"at_s": 1, "away_s": 40}])
st, r = training("clear", 3)
check("an unverified session does not clear Lock in", st == 409)
focus(tok_t, 30, 1)
st, r = training("clear", 3)
check("a 1-minute session is too short for Lock in", st == 409)
trial(tok_t, "plank", value=60, confidence=0.9)
st, r = training("clear", 2)
check("a plank is not the push-up Trial", st == 409)
trial(tok_t, "pushups", value=20, duration_s=60, confidence=0.9)
st, r = training("clear", 2)
check("Prove it clears after a push-up Trial", st == 200 and r["cleared"] is True)
focus(tok_t, 20, 3)
st, r = training("clear", 3)
check("Lock in clears after a verified 3-minute session", st == 200 and r["cleared"] is True)
grants = {g["grant_key"] for g in rows("rested_grants", uid_t) if g["grant_key"]}
check("each chapter granted its Rested XP once", {"training:ch2", "training:ch3"} <= grants)
training("clear", 2)
check("clearing again grants nothing more", len(rows("rested_grants", uid_t, "&grant_key=eq.training:ch2")) == 1)

# ---- Touch grass --------------------------------------------------------------------------------------------------------------
training("dismiss")
q = {x["type"]: x for x in rows("quests", uid_t) if x["scope"] == "first"}
check("Touch grass is open after Training", q["touch_grass"]["status"] == "open")
st, r = trial(tok_t, "cooper", track=run_track(3.0))
check("a Cooper run is accepted", st == 200)
q = {x["type"]: x for x in rows("quests", uid_t) if x["scope"] == "first"}
check("a verified Cooper run completes Touch grass", q["touch_grass"]["status"] == "done")
check("and unlocks its badge", any(c["id"] == "badge:touch_grass" for c in rows("user_cosmetics", uid_t)))

# ---- forgery: clients cannot write any of this --------------------------------------------------------------------------------
for table, body in [
    ("trial_results", {"user_id": uid, "client_id": str(uuid.uuid4()), "trial": "pushups", "value": 99, "duration_s": 60, "percentile": 99}),
    ("focus_sessions", {"user_id": uid, "client_id": str(uuid.uuid4()), "tag": "study", "skill_id": "study", "planned_min": 60, "actual_min": 60, "started_at": "2026-11-01T00:00:00Z", "ended_at": "2026-11-01T01:00:00Z", "verified": True}),
    ("capability_signals", {"user_id": uid, "attr": "STR", "kind": "pushup_trial", "value": 99, "percentile": 99, "measured_at": "2026-11-01T00:00:00Z"}),
]:
    st, _ = call("POST", f"/rest/v1/{table}", body, tok)
    check(f"a user cannot insert into {table}", st in (401, 403))
st, _ = call("PATCH", f"/rest/v1/trial_results?user_id=eq.{uid}", {"percentile": 99}, tok)
check("a user cannot edit a Trial result", rows("trial_results", uid)[0]["percentile"] < 99)
tok_o, uid_o = new_user()
st, r = call("GET", f"/rest/v1/trial_results?user_id=eq.{uid}", None, tok_o)
check("another user sees none of it", st == 200 and r == [])
st, r = call("GET", f"/rest/v1/focus_sessions?user_id=eq.{uid_f}", None, tok_o)
check("nor the focus sessions", st == 200 and r == [])
st, r = call("POST", "/functions/v1/trial", {"trial": "pushups", "client_id": str(uuid.uuid4())}, None)
check("the functions need a signed-in user", st == 401)

# ---- a typed-in VO2max does not become a capability (rule 1) -----------------------------------------------------------------
tok_v, uid_v = new_user()
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"
now = datetime.datetime.now(datetime.timezone.utc)
call("POST", "/rest/v1/sources", {"user_id": uid_v, "kind": "healthkit"}, tok_v)
call("POST", "/rest/v1/consents", {"user_id": uid_v, "kind": "healthkit", "version": "x"}, tok_v)
d = now - datetime.timedelta(days=2)
run = {"uuid": "r1", "type": "WORKOUT", "value": None, "unit": None, "date_from": (d).isoformat(), "date_to": (d + datetime.timedelta(minutes=30)).isoformat(), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 5000}}
typed = {"uuid": "v-typed", "type": "VO2MAX", "value": 60.0, "unit": "mL/min·kg", "date_from": d.isoformat(), "date_to": d.isoformat(), "source_id": "com.example.typed", "recording_method": "manual"}
call("POST", "/functions/v1/ingest", {"points": [run, typed], "final": True}, tok_v)
check("a typed VO2max leaves AGI Unrated", snap(uid_v, "AGI")["reason"]["unrated"] is True)
watch = {"uuid": "v-watch", "type": "VO2MAX", "value": 44.0, "unit": "mL/min·kg", "date_from": d.isoformat(), "date_to": d.isoformat(), "source_id": WATCH, "recording_method": "automatic"}
call("POST", "/functions/v1/ingest", {"points": [watch], "final": True}, tok_v)
s = snap(uid_v, "AGI")
check("a watch VO2max rates AGI (60th percentile at 44 for a 30-year-old man)", s["reason"]["unrated"] is False and abs(s["reason"]["capability"]["percentile"] - 60) < 0.5)

sys.exit(1 if failed else 0)
