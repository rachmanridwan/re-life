#!/usr/bin/env python3
"""Local end-to-end check of M4 (habits, quests, to-dos). Same prerequisites as e2e_recompute.py.
Real GitHub closure depends on the GitHub connector (deferred to the owner); here the merged PR is
inserted through the service role, exactly as the connector would store it.
Usage: python3 tool/e2e_m4.py <publishable-key> <local service-role JWT>"""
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


_, a = call("POST", "/auth/v1/signup", {"email": f"e2e-{uuid.uuid4().hex[:8]}@example.com", "password": "correct-horse-battery"})
tok, uid = a["access_token"], a["user"]["id"]
call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "birth_year": 1996}, tok)
call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok)
call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "x"}, tok)


def recompute():
    st, r = call("POST", "/functions/v1/recompute", {"mode": "user", "user_id": uid}, key=SERVICE)
    assert st == 200 and r["users"] == 1, (st, r)


rows = lambda table, q="": admin("GET", f"/rest/v1/{table}?user_id=eq.{uid}{q}")[1]
char = lambda: rows("character")[0]

now_local = datetime.datetime.now(JAKARTA)
today_local = now_local.date()
utc = lambda d: d.astimezone(datetime.timezone.utc).isoformat()

# ---- the sleep habit (acceptance) --------------------------------------------------------------------
st, h = call("POST", "/rest/v1/habits", {"user_id": uid, "name": "Sleep before 23:00", "verified": True, "rule": {"type": "sleep_before", "time": "23:00"}, "created_on": "2020-01-01"}, tok, prefer="return=representation")
check("client can create a verified habit", st == 201)
habit_id = h[0]["id"]
check("created_on is set by the server to today, not the forged past date", h[0]["created_on"] == str(today_local))

# ---- baseline: a few runs so the character has XP and attributes -----------------------------------
points = []
for i in range(2, 12):
    d = datetime.datetime.combine(today_local - datetime.timedelta(days=i), datetime.time(6, 10), JAKARTA)
    points.append({"uuid": f"run{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=40)), "source_id": WATCH,
                   "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 7000}})
st, r = call("POST", "/functions/v1/ingest", {"points": points, "final": True}, tok)
check("baseline ingest", st == 200 and r["projected"] is True)

onset = datetime.datetime.combine(today_local - datetime.timedelta(days=1), datetime.time(22, 30), JAKARTA)
sleep = []
t = onset
for s in range(5):  # five stage segments, 7 h 25 m asleep in total
    sleep.append({"uuid": f"sleep-{s}", "type": "SLEEP_ASLEEP", "value": None, "unit": None, "date_from": utc(t), "date_to": utc(t + datetime.timedelta(minutes=85)), "source_id": WATCH, "recording_method": "automatic"})
    t += datetime.timedelta(minutes=89)
st, r = call("POST", "/functions/v1/ingest", {"points": sleep, "final": True}, tok)
check("last night's sleep ingested and projected", st == 200 and r["projected"] is True)
checks = rows("habit_checks", f"&habit_id=eq.{habit_id}")
check("the check for this morning passed by itself", len(checks) == 1 and checks[0]["passed"] is True and checks[0]["source"] == "auto" and checks[0]["date"] == str(today_local))
wil = [s for s in rows("attribute_snapshots", "&attr=eq.WIL&order=date.desc&limit=1")][0]
adherence = [p for p in wil["reason"]["parts"] if p["key"] == "adherence"][0]
check("WIL adherence part is above 0", adherence["value"] > 0)

# ---- quests ---------------------------------------------------------------------------------------------
quests = rows("quests")
daily = [q for q in quests if q["scope"] == "daily"]
weekly = [q for q in quests if q["scope"] == "weekly"]
check("three daily and two weekly quests were created", len(daily) == 3 and len(weekly) == 2)
check("the habit became the second daily quest and finished with its check", [q for q in daily if q["slot"] == 2][0]["type"] == "habit" and [q for q in daily if q["slot"] == 2][0]["status"] == "done")
before = sorted(q["id"] for q in quests)
recompute()
check("quests are not regenerated by a later recompute", sorted(q["id"] for q in rows("quests")) == before)
grants = rows("rested_grants", "&reason=like.quest*")
check("a finished quest granted Rested XP exactly once", len(grants) == 1 and grants[0]["quest_id"] is not None)
recompute()
check("and still once after another recompute", len(rows("rested_grants", "&reason=like.quest*")) == 1)
st, _ = call("POST", "/rest/v1/quests", {"user_id": uid, "scope": "daily", "period_start": str(today_local), "period_end": str(today_local), "slot": 9, "type": "steps", "title": "x", "target": 1}, tok)
check("a user cannot write quests", st in (401, 403))
st, _ = call("POST", "/rest/v1/rested_grants", {"user_id": uid, "xp": 999, "reason": "me"}, tok)
check("a user cannot grant themselves Rested XP", st in (401, 403))

# ---- plain to-do (acceptance) -----------------------------------------------------------------------------------
recompute()
base_char = char()
base_skills = rows("user_skills", "&order=skill_id")
base_snaps = rows("attribute_snapshots", "&order=date,attr")
st, td = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "Call landlord", "category": "life", "size": "L", "kind": "plain", "done_at": "2020-01-01T00:00:00Z"}, tok, prefer="return=representation")
check("client can create a plain to-do (a forged done_at is ignored)", st == 201 and td[0]["done_at"] is None)
todo_id = td[0]["id"]
st, r = call("PATCH", f"/rest/v1/todos?id=eq.{todo_id}", {"done_at": "2020-01-01T00:00:00Z"}, tok, prefer="return=representation")
check("ticking works, and the server sets the time (no backdating)", st == 200 and r[0]["done_at"][:4] == str(today_local.year))
time.sleep(3.2)
st, r = call("POST", "/functions/v1/refresh", {}, tok)
check("the app can refresh its own projection", st == 200 and r["projected"] is True)
after = char()
check("ticking an L task raised character XP by exactly 50", abs(after["total_xp"] - base_char["total_xp"] - 50) < 1e-6)
check("and changed no skill", rows("user_skills", "&order=skill_id") == base_skills)
check("and no attribute", rows("attribute_snapshots", "&order=date,attr") == base_snaps)
st, r = call("POST", "/functions/v1/refresh", {}, tok)
check("refresh is throttled", st == 200 and r.get("throttled") is True)
for i in range(3):
    st, t2 = call("POST", "/rest/v1/todos", {"user_id": uid, "title": f"More {i}", "category": "life", "size": "L", "kind": "plain"}, tok, prefer="return=representation")
    call("PATCH", f"/rest/v1/todos?id=eq.{t2[0]['id']}", {"done_at": "2026-01-01T00:00:00Z"}, tok)
recompute()
check("task XP is capped per day (4 x L = 200 -> 100)", abs(char()["total_xp"] - base_char["total_xp"] - 100) < 1e-6)
call("PATCH", f"/rest/v1/todos?id=eq.{todo_id}", {"done_at": None}, tok)

# ---- forgery attempts ---------------------------------------------------------------------------------------------
st, _ = call("PATCH", f"/rest/v1/todos?id=eq.{todo_id}", {"size": "S"}, tok)
check("size cannot be changed after creation", st >= 400)
st, _ = call("PATCH", f"/rest/v1/todos?id=eq.{todo_id}", {"kind": "linked"}, tok)
check("kind cannot be changed", st >= 400)
st, _ = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "p", "category": "build", "size": "M", "kind": "proof", "skill_id": "programming"}, tok)
check("proof to-dos are refused for now", st >= 400)
st, _ = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "p", "category": "nonsense", "size": "M", "kind": "plain"}, tok)
check("unknown category refused", st >= 400)
st, _ = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "p", "category": "body", "size": "M", "kind": "linked", "skill_id": "programming", "link_rule": {"kind": "pr_merged"}}, tok)
check("a skill outside the category is refused", st >= 400)
st, _ = call("POST", "/rest/v1/habits", {"user_id": uid, "name": "bad", "verified": True, "rule": {"type": "teleport"}}, tok)
check("an unsupported habit rule is refused", st >= 400)
st, _ = call("PATCH", f"/rest/v1/habits?id=eq.{habit_id}", {"rule": {"type": "sleep_before", "time": "23:59"}}, tok)
check("a habit's rule is locked after creation", st >= 400)
st, _ = call("POST", "/rest/v1/habit_checks", {"habit_id": habit_id, "user_id": uid, "date": str(today_local - datetime.timedelta(days=3)), "passed": True}, tok)
check("a user cannot check off a VERIFIED habit by hand", st in (401, 403))
st, mh = call("POST", "/rest/v1/habits", {"user_id": uid, "name": "Journal", "verified": False}, tok, prefer="return=representation")
check("a manual habit can be created", st == 201)
st, _ = call("POST", "/rest/v1/habit_checks", {"habit_id": mh[0]["id"], "user_id": uid, "date": str(today_local), "passed": True, "source": "manual"}, tok)
check("and checked off by hand (streak only)", st == 201)
st, _ = call("POST", "/rest/v1/habit_checks", {"habit_id": mh[0]["id"], "user_id": uid, "date": str(today_local - datetime.timedelta(days=1)), "passed": True, "source": "auto"}, tok)
check("a manual habit cannot masquerade as an auto check", st in (401, 403))

# ---- linked task (acceptance) ---------------------------------------------------------------------------------------
st, lt = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "Ship login feature", "category": "build", "size": "M", "kind": "linked", "skill_id": "programming", "link_rule": {"kind": "pr_merged"}}, tok, prefer="return=representation")
check("client can create a linked to-do", st == 201)
linked_id = lt[0]["id"]
st, _ = call("PATCH", f"/rest/v1/todos?id=eq.{linked_id}", {"done_at": "2026-11-27T00:00:00Z"}, tok)
check("a linked to-do cannot be ticked by hand", st >= 400)
_, gh = admin("POST", "/rest/v1/sources", {"user_id": uid, "kind": "github"}, prefer="return=representation")
t_end = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(minutes=1)
_, evs = admin("POST", "/rest/v1/events", {"user_id": uid, "source_id": gh[0]["id"], "external_id": "pr-212", "kind": "pr_merged", "activity": "programming",
                                         "start_at": (t_end - datetime.timedelta(minutes=5)).isoformat(), "end_at": t_end.isoformat(), "quantity": {"repo": "jexa/api"}, "tier": "A"}, prefer="return=representation")
before_char = char()["total_xp"]
recompute()
done = admin("GET", f"/rest/v1/todos?id=eq.{linked_id}")[1][0]
check("the linked task closed itself when the PR merged", done["done_at"] is not None and done["closed_by_event_id"] == evs[0]["id"])
ledger = rows("xp_ledger", f"&task_id=eq.{linked_id}")
check("it awarded its size bonus (M = 25) to Programming as platform-verified XP", len(ledger) == 1 and ledger[0]["skill_id"] == "programming" and ledger[0]["tier"] == "A" and abs(ledger[0]["raw_xp"] - 25) < 1e-6)
check("and the outcome's own XP (20) counted as well", abs(char()["total_xp"] - before_char - 45) < 1e-6)
_, evs2 = admin("POST", "/rest/v1/events", {"user_id": uid, "source_id": gh[0]["id"], "external_id": "pr-old", "kind": "pr_merged", "activity": "programming",
                                          "start_at": "2026-01-01T10:00:00Z", "end_at": "2026-01-01T10:05:00Z", "quantity": {}, "tier": "A"}, prefer="return=representation")
_, lt2 = call("POST", "/rest/v1/todos", {"user_id": uid, "title": "Second feature", "category": "build", "size": "S", "kind": "linked", "link_rule": {"kind": "pr_merged"}}, tok, prefer="return=representation")
recompute()
check("an outcome from before the task existed cannot close it", admin("GET", f"/rest/v1/todos?id=eq.{lt2[0]['id']}")[1][0]["done_at"] is None)

sys.exit(1 if failed else 0)
