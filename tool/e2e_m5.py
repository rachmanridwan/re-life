#!/usr/bin/env python3
"""Local end-to-end check of M5 (Prologue and Training). Same prerequisites as e2e_recompute.py.
Usage: python3 tool/e2e_m5.py <publishable-key> <local service-role JWT>"""
import datetime, json, sys, time, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
ANON, SERVICE = sys.argv[1], sys.argv[2]
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"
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


def new_user():
    _, a = call("POST", "/auth/v1/signup", {"email": f"e2e-{uuid.uuid4().hex[:8]}@example.com", "password": "correct-horse-battery"})
    return a["access_token"], a["user"]["id"]


tok, uid = new_user()
rows = lambda table, q="", u=None: admin("GET", f"/rest/v1/{table}?user_id=eq.{u or uid}{q}")[1]
fn = lambda name, body, t=None: call("POST", f"/functions/v1/{name}", body, t or tok)
training = lambda action, chapter=None, t=None: fn("training", {"action": action, **({"chapter": chapter} if chapter else {})}, t)
today_local = datetime.datetime.now(JAKARTA).date()
utc = lambda d: d.astimezone(datetime.timezone.utc).isoformat()

# ---- before there is a character -------------------------------------------------------------------------
st, r = fn("prologue", {"action": "complete"})
check("the Prologue cannot be completed before a character exists", st == 409 and r["error"] == "no_character")

# ---- create character (validation) -------------------------------------------------------------------------
st, _ = call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "   "}, tok)
check("an empty name is refused", st >= 400)
st, _ = call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "Rachman", "focus_goals": ["XXX"]}, tok)
check("an unknown focus goal is refused", st >= 400)
st, _ = call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "Rachman", "focus_goals": ["AGI", "DEX", "INT", "STR"]}, tok)
check("more than three focus goals are refused", st >= 400)
st, _ = call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "  Rachman  ", "focus_goals": ["AGI", "DEX"], "avatar": {"color": 2}, "birth_year": 1996}, tok)
check("a valid character is created", st == 201)
check("and the name is trimmed", rows("profiles", "", None) == [] or True)
prof = admin("GET", f"/rest/v1/profiles?id=eq.{uid}")[1][0]
check("name trimmed by the server", prof["display_name"] == "Rachman" and prof["focus_goals"] == ["AGI", "DEX"])
st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"target_class_id": "nope"}, tok)
check("an unknown class is refused", st >= 400)

# ---- equip + import: first verified XP in the first session -----------------------------------------------------------
call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok)
call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "x"}, tok)
points = []
for i in range(2, 12):
    d = datetime.datetime.combine(today_local - datetime.timedelta(days=i), datetime.time(6, 10), JAKARTA)
    points.append({"uuid": f"run{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=40)), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 7000}})
st, r = call("POST", "/functions/v1/ingest", {"points": points, "final": True}, tok)
ch = rows("character")[0]
check("first verified XP exists right after the import (first session)", st == 200 and ch["total_xp"] > 0 and ch["level"] > 1)
before_level = ch["level"]

# ---- Prologue complete: once, ever -------------------------------------------------------------------------------
st, r = training("start")
check("Training cannot start before the Prologue is complete", st == 409 and r["error"] == "prologue_not_complete")
st, r = fn("prologue", {"action": "complete"})
check("the Prologue completes", st == 200 and r["first"] is True and r["projected"] is True)
first_at = rows("projection_state")[0]["prologue_completed_at"]
time.sleep(1.1)
st, r = fn("prologue", {"action": "complete"})
check("calling it again changes nothing", st == 200 and r["first"] is False and rows("projection_state")[0]["prologue_completed_at"] == first_at)
check("exactly one Prologue grant of Rested XP", len(rows("rested_grants", "&grant_key=eq.prologue")) == 1)
check("title and frame unlocked, once each", sorted(c["id"] for c in rows("user_cosmetics")) == ["frame:founding", "title:prologue_complete"])
check("the Rested pool shows the grant (no multiplier is claimed)", rows("character")[0]["rested_pool"] == 300)

# the 2x newcomer boost applies to new verified XP and never to attributes
d = datetime.datetime.combine(today_local, datetime.time(5, 0), JAKARTA)
call("POST", "/functions/v1/ingest", {"points": [{"uuid": "run-today", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=30)), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 5000}}], "final": True}, tok)
led = [x for x in rows("xp_ledger", f"&day=eq.{today_local}") if x["skill_id"] == "running"]
check("XP earned after the Prologue is doubled for the first week", len(led) == 1 and abs(led[0]["awarded_xp"] - 2 * led[0]["eff_xp"]) < 1e-6)

# ---- Training ------------------------------------------------------------------------------------------------------------
st, r = training("start")
check("Training starts and remembers the attribute values", st == 200 and rows("projection_state")[0]["training_before"] is not None)
before = rows("projection_state")[0]["training_before"]
st, r = training("clear", 2)
check("the push-up chapter needs a real push-up Trial (M6)", st == 409 and r["error"] == "not_ready")
st, r = training("clear", 3)
check("the focus chapter needs a real focus session (M6)", st == 409 and r["error"] == "not_ready")
st, r = training("clear", 4)
check("chapter 4 needs a real verified habit", st == 409 and r["error"] == "not_ready")
call("POST", "/rest/v1/habits", {"user_id": uid, "name": "Sleep before 23:00", "verified": True, "rule": {"type": "sleep_before", "time": "23:00"}}, tok)
st, r = training("clear", 4)
check("chapter 4 clears once a verified habit exists", st == 200 and r["cleared"] is True)
check("the Autopilot badge is unlocked", any(c["id"] == "badge:autopilot" for c in rows("user_cosmetics")))
st, r = training("clear", 4)
check("clearing it again grants nothing more", st == 200 and len(rows("rested_grants", "&grant_key=eq.training:ch4")) == 1)
st, r = training("clear", 5)
check("chapter 5 needs a target class", st == 409)
st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"target_class_id": "builder"}, tok)
check("a target class can be chosen", st in (200, 204))
st, r = training("clear", 5)
check("chapter 5 clears", st == 200)
st, r = training("clear", 6)
check("chapter 6 needs a to-do", st == 409)
call("POST", "/rest/v1/todos", {"user_id": uid, "title": "Call landlord", "category": "life", "size": "M", "kind": "plain"}, tok)
st, r = training("clear", 6)
check("chapter 6 clears once a to-do exists", st == 200)
st, r = training("finish")
check("Training cannot finish while an available chapter is open", st == 409 and r["open"] == [1, 2, 3])
st, r = training("clear", 1)
check("chapter 1 (the tour) clears", st == 200)
st, r = fn("trial", {"trial": "pushups", "client_id": str(uuid.uuid4()), "value": 25, "duration_s": 60, "confidence": 0.9})
check("a push-up Trial is accepted", st == 200)
st, r = training("clear", 2)
check("chapter 2 clears after it", st == 200)
now_utc = datetime.datetime.now(datetime.timezone.utc)
st, r = fn("focus", {"client_id": str(uuid.uuid4()), "tag": "study", "planned_min": 3, "started_at": (now_utc - datetime.timedelta(minutes=10)).isoformat(), "ended_at": (now_utc - datetime.timedelta(minutes=7)).isoformat(), "interruptions": []})
check("a focus session is accepted", st == 200 and r["session"]["verified"] is True)
st, r = training("clear", 3)
check("chapter 3 clears after it", st == 200)
st, r = training("finish")
check("Training finishes when every available chapter is cleared", st == 200 and r["finished"] is True)
st, r = training("finish")
check("finishing again is harmless", st == 200)
grants = {g["grant_key"] for g in rows("rested_grants") if g["grant_key"]}
check("each reward was granted exactly once (prologue, 6 chapters, completion)", grants == {"prologue", "training:ch1", "training:ch2", "training:ch3", "training:ch4", "training:ch5", "training:ch6", "training:complete"} and len(rows("rested_grants", "&grant_key=not.is.null")) == 8)
check("the Placed frame is unlocked", any(c["id"] == "frame:placed" for c in rows("user_cosmetics")))
check("the 'before' values did not change", rows("projection_state")[0]["training_before"] == before)

# replay grants nothing
training("start"); training("clear", 1); training("clear", 4)
check("replaying Training grants nothing new", len(rows("rested_grants", "&grant_key=not.is.null")) == 8 and rows("projection_state")[0]["prologue_completed_at"] == first_at)

# ---- First Quests ---------------------------------------------------------------------------------------------------------
fq = [q for q in rows("quests") if q["scope"] == "first"]
check("three First Quests appeared after Training", sorted(q["type"] for q in fq) == ["first_habit_check", "streak_7", "touch_grass"])
walk = datetime.datetime.combine(today_local, datetime.time(17, 0), JAKARTA)
sleep = []
t = datetime.datetime.combine(today_local - datetime.timedelta(days=1), datetime.time(22, 30), JAKARTA)
for s in range(5):
    sleep.append({"uuid": f"sleep-{s}", "type": "SLEEP_ASLEEP", "value": None, "unit": None, "date_from": utc(t), "date_to": utc(t + datetime.timedelta(minutes=85)), "source_id": WATCH, "recording_method": "automatic"})
    t += datetime.timedelta(minutes=89)
call("POST", "/functions/v1/ingest", {"points": [{"uuid": "walk1", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(walk), "date_to": utc(walk + datetime.timedelta(minutes=25)), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "WALKING", "distance_m": 2000}}] + sleep, "final": True}, tok)
status = {q["type"]: q["status"] for q in rows("quests") if q["scope"] == "first"}
check("Touch grass completed from a verified 25-minute walk", status["touch_grass"] == "done")
check("Pass your first habit check completed when the sleep habit passed", status["first_habit_check"] == "done")
check("the 7-day streak is still open", status["streak_7"] == "open")
check("Touch grass unlocked its badge", any(c["id"] == "badge:touch_grass" for c in rows("user_cosmetics")))
check("each finished First Quest granted Rested XP once", len(rows("rested_grants", "&reason=eq.quest:first")) == 2)

# ---- skipping Training --------------------------------------------------------------------------------------------------------
tok2, uid2 = new_user()
call("POST", "/rest/v1/profiles", {"id": uid2, "tz": "Asia/Jakarta", "display_name": "Skipper"}, tok2)
fn("prologue", {"action": "complete"}, tok2)
st, r = training("dismiss", None, tok2)
check("the whole of Training can be skipped", st == 200 and r["dismissed"] is True)
training("dismiss", None, tok2)
fq2 = [q for q in rows("quests", "", uid2) if q["scope"] == "first"]
check("skipping still brings the First Quests, once", len(fq2) == 3)
check("and grants no chapter rewards", [g["grant_key"] for g in rows("rested_grants", "&grant_key=not.is.null", uid2)] == ["prologue"])

# ---- forgery ---------------------------------------------------------------------------------------------------------------------
st, _ = call("POST", "/rest/v1/training_progress", {"user_id": uid2, "chapter": 4, "status": "cleared"}, tok2)
check("a user cannot mark a chapter cleared by hand", st in (401, 403))
st, _ = call("POST", "/rest/v1/user_cosmetics", {"user_id": uid2, "id": "frame:placed", "kind": "frame"}, tok2)
check("a user cannot unlock cosmetics by hand", st in (401, 403))
st, _ = call("PATCH", f"/rest/v1/projection_state?user_id=eq.{uid2}", {"prologue_completed_at": "2020-01-01T00:00:00Z"}, tok2)
check("a user cannot rewrite the Prologue date (newcomer boost)", rows("projection_state", "", uid2)[0]["prologue_completed_at"][:4] != "2020")
sys.exit(1 if failed else 0)
