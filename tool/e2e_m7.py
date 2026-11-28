#!/usr/bin/env python3
"""Local end-to-end check of M7 (classes, achievements, patch notes). Same prerequisites as e2e_m6.py.
Usage: python3 tool/e2e_m7.py <publishable-key> <local service-role JWT>"""
import datetime, json, sys, urllib.request, uuid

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


admin = lambda m, p, b=None: call(m, p, b, token=SERVICE, key=SERVICE)
failed = False


def check(name, cond):
    global failed
    print(("PASS " if cond else "FAIL ") + name)
    failed = failed or not cond


def new_user():
    _, a = call("POST", "/auth/v1/signup", {"email": f"e2e-{uuid.uuid4().hex[:8]}@example.com", "password": "correct-horse-battery"})
    tok, uid = a["access_token"], a["user"]["id"]
    call("POST", "/rest/v1/profiles", {"id": uid, "tz": "Asia/Jakarta", "display_name": "Tester", "birth_year": 1996, "sex_for_norms": "male"}, tok)
    call("POST", "/rest/v1/sources", {"user_id": uid, "kind": "healthkit"}, tok)
    call("POST", "/rest/v1/consents", {"user_id": uid, "kind": "healthkit", "version": "x"}, tok)
    return tok, uid


rows = lambda table, uid, q="": admin("GET", f"/rest/v1/{table}?user_id=eq.{uid}{q}")[1]
today = datetime.datetime.now(JAKARTA).date()
utc = lambda d: d.astimezone(datetime.timezone.utc).isoformat()


def runs(days_back, minutes=60, recording="automatic", prefix="run"):
    pts = []
    for i in range(1, days_back + 1):
        d = datetime.datetime.combine(today - datetime.timedelta(days=i), datetime.time(6, 10), JAKARTA)
        pts.append({"uuid": f"{prefix}{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=minutes)), "source_id": WATCH if recording == "automatic" else "com.example.typed", "recording_method": recording, "workout": {"type": "RUNNING", "distance_m": 8000}})
    return pts


# ---- a person with verified history ---------------------------------------------------------------------------
tok, uid = new_user()
check("a brand-new character has no classes, achievements or patch notes", rows("user_classes", uid) == [] and rows("user_achievements", uid) == [] and rows("patch_notes", uid) == [])
st, r = call("POST", "/functions/v1/ingest", {"points": runs(24), "final": True}, tok)
check("24 days of verified runs are ingested", st == 200 and r["projected"] is True)
call("POST", "/functions/v1/prologue", {"action": "complete"}, tok)

classes = {c["class_id"]: c for c in rows("user_classes", uid)}
check("Runner is earned at Rookie and awake", classes["runner"]["rank"] >= 1 and classes["runner"]["dormant"] is False and classes["runner"]["held_since"] is not None)
check("its history records the day it was earned", classes["runner"]["history"][0]["event"] == "earned")
check("classes the person has not earned stay at rank 0", all(c["rank"] == 0 for k, c in classes.items() if k in ("scholar", "lifter", "main_character")))
ach = {a["achievement_id"]: a for a in rows("user_achievements", uid)}
check("skill and streak achievements unlocked from real data", {"ms_skill_10", "cons_streak_7"} <= set(ach))
check("the Prologue achievement unlocks after the Prologue", "tut_prologue" in ach)
check("nothing the person never did is unlocked", not ({"ms_skill_99", "trial_first", "std_vo2_good", "cons_streak_30"} & set(ach)))
titles = {c["id"] for c in rows("user_cosmetics", uid) if c["kind"] == "title"}
check("each achievement unlocked a title", {"title:ms_skill_10", "title:cons_streak_7"} <= titles)

# ---- rewards never touch stats --------------------------------------------------------------------------------------------
snap = lambda: sorted((s["date"], s["attr"], round(s["shown"], 6)) for s in rows("attribute_snapshots", uid))
before, ledger_before, pool_before = snap(), len(rows("xp_ledger", uid)), rows("character", uid)[0]["rested_pool"]
before_ach = {a["achievement_id"]: a["unlocked_on"] for a in rows("user_achievements", uid)}
st, r = call("POST", "/functions/v1/refresh", {}, tok)
check("a recompute changes no stat, no XP and no Rested pool because of achievements", snap() == before and len(rows("xp_ledger", uid)) == ledger_before and rows("character", uid)[0]["rested_pool"] == pool_before)
check("and no unlock date moves", {a["achievement_id"]: a["unlocked_on"] for a in rows("user_achievements", uid)} == before_ach)
check("no Rested XP was granted for an achievement", all("achievement" not in (g.get("reason") or "") for g in rows("rested_grants", uid)))

# ---- weekly patch notes -------------------------------------------------------------------------------------------------
notes = rows("patch_notes", uid, "&order=week_start")
check("completed weeks got a patch note", len(notes) >= 2)
check("each note starts on a Monday", all(datetime.date.fromisoformat(n["week_start"]).weekday() == 0 for n in notes))
check("no note for the current, unfinished week", all(datetime.date.fromisoformat(n["week_start"]) + datetime.timedelta(days=6) < today for n in notes))
first = notes[0]["json"]
check("a note lists real changes with reasons", any(b["reasons"] and b["delta"] > 0 for n in notes for b in n["json"]["buffs"]))
check("a note carries known issues and the week's range", first["known_issues"] and first["week_start"] == notes[0]["week_start"])
check("every note has its sections", all(isinstance(n["json"][k], list) for n in notes for k in ("buffs", "nerfs", "level_ups", "classes", "achievements", "new_content", "known_issues")))
check("a week is written only once it is old enough for late syncs to have arrived", all((today - datetime.date.fromisoformat(n["week_start"])).days - 6 >= 2 for n in notes))
count = len(notes)
call("POST", "/functions/v1/refresh", {}, tok)
check("a second recompute writes no duplicate note", len(rows("patch_notes", uid)) == count)
check("an unchanged week is not rewritten", [n["json"] for n in rows("patch_notes", uid, "&order=week_start")] == [n["json"] for n in notes])

# ---- late data: an unopened note follows the data, an opened one is frozen -------------------------------------------------------
opened_wk = notes[0]["week_start"]
open_st, _ = call("PATCH", f"/rest/v1/patch_notes?user_id=eq.{uid}&week_start=eq.{opened_wk}", {"opened_at": "2026-11-29T00:00:00Z"}, tok)
latest = notes[-1]
snapshot_open = rows("patch_notes", uid, f"&week_start=eq.{opened_wk}")[0]["json"]


def lifts_in(week_start, n=6):
    pts = []
    ws = datetime.date.fromisoformat(week_start)
    for i in range(n):
        d = datetime.datetime.combine(ws + datetime.timedelta(days=i), datetime.time(18, 0), JAKARTA)
        pts.append({"uuid": f"late-{week_start}-{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=90)), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "TRADITIONAL_STRENGTH_TRAINING"}})
    return pts


before_latest = rows("patch_notes", uid, f"&week_start=eq.{latest['week_start']}")[0]["json"]
call("POST", "/functions/v1/ingest", {"points": lifts_in(latest["week_start"]) + lifts_in(opened_wk), "final": True}, tok)
after_latest = rows("patch_notes", uid, f"&week_start=eq.{latest['week_start']}")[0]["json"]
check("late data for a completed week changes its note while it is unopened", after_latest != before_latest)
check("a note the person has opened keeps exactly what they read", rows("patch_notes", uid, f"&week_start=eq.{opened_wk}")[0]["json"] == snapshot_open)
notes = rows("patch_notes", uid, "&order=week_start")

# ---- the person's own writes -----------------------------------------------------------------------------------------------------
wk = notes[1]["week_start"]
st, _ = call("PATCH", f"/rest/v1/patch_notes?user_id=eq.{uid}&week_start=eq.{wk}", {"json": {"buffs": []}}, tok)
check("a patch note cannot be edited by its owner", rows("patch_notes", uid, f"&week_start=eq.{wk}")[0]["json"] == notes[1]["json"])
st, _ = call("PATCH", f"/rest/v1/patch_notes?user_id=eq.{uid}&week_start=eq.{wk}", {"opened_at": "2026-11-29T00:00:00Z"}, tok)
opened = rows("patch_notes", uid, f"&week_start=eq.{wk}")[0]["opened_at"]
check("but it can be marked as opened", opened is not None)
call("PATCH", f"/rest/v1/patch_notes?user_id=eq.{uid}&week_start=eq.{wk}", {"opened_at": "2030-01-01T00:00:00Z"}, tok)
check("and only once", rows("patch_notes", uid, f"&week_start=eq.{wk}")[0]["opened_at"] == opened)
for table, body in [("user_classes", {"user_id": uid, "class_id": "main_character", "family": "rare", "kind": "rare", "rank": 1}), ("user_achievements", {"user_id": uid, "achievement_id": "ms_skill_99", "unlocked_on": "2026-01-01"}), ("patch_notes", {"user_id": uid, "week_start": "2026-01-05", "json": {}})]:
    st, _ = call("POST", f"/rest/v1/{table}", body, tok)
    check(f"a user cannot insert into {table}", st in (401, 403))

st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"main_class_id": "scholar"}, tok)
check("a class that is not earned cannot be the main class", st >= 400)
st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"main_class_id": "runner"}, tok)
check("an earned class can", st in (200, 204) and admin("GET", f"/rest/v1/profiles?id=eq.{uid}")[1][0]["main_class_id"] == "runner")
st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"displayed_title": "title:ms_skill_99"}, tok)
check("a title that is not unlocked cannot be displayed", st >= 400)
st, _ = call("PATCH", f"/rest/v1/profiles?id=eq.{uid}", {"displayed_title": "title:ms_skill_10"}, tok)
check("an unlocked title can", st in (200, 204) and admin("GET", f"/rest/v1/profiles?id=eq.{uid}")[1][0]["displayed_title"] == "title:ms_skill_10")

tok2, uid2 = new_user()
for t in ("user_classes", "user_achievements", "patch_notes"):
    st, r = call("GET", f"/rest/v1/{t}?user_id=eq.{uid}", None, tok2)
    check(f"another user sees none of {t}", st == 200 and r == [])

# ---- LEAK: self-reported data earns no class and no achievement ----------------------------------------------------------------------
tok3, uid3 = new_user()
call("POST", "/functions/v1/ingest", {"points": runs(24, 180, "manual", "typed"), "final": True}, tok3)
check("typed-in runs earn no class", all(c["rank"] == 0 for c in rows("user_classes", uid3)))
check("and no achievement", rows("user_achievements", uid3) == [])
check("and no patch-note buff", all(not n["json"]["buffs"] for n in rows("patch_notes", uid3)))

sys.exit(1 if failed else 0)
