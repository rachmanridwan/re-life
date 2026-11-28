#!/usr/bin/env python3
"""Local end-to-end check of M9 (export, per-source deletion, account deletion, Inn). Same prerequisites as e2e_m7.py.
Usage: python3 tool/e2e_m9.py <publishable-key> <local service-role JWT>"""
import datetime, json, subprocess, sys, urllib.request, uuid

BASE = "http://127.0.0.1:54421"
ANON, SERVICE = sys.argv[1], sys.argv[2]
WATCH = "com.apple.health.5F2C3D1A-0000-4000-8000-000000000001"
JAKARTA = datetime.timezone(datetime.timedelta(hours=7))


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
    return tok, uid, a["user"]["email"]


today = datetime.datetime.now(JAKARTA).date()
utc = lambda d: d.astimezone(datetime.timezone.utc).isoformat()
rows = lambda table, uid, key="user_id", q="": admin("GET", f"/rest/v1/{table}?{key}=eq.{uid}{q}")[1]
fn = lambda name, body, tok: call("POST", f"/functions/v1/{name}", body, tok)


def runs(n=14):
    pts = []
    for i in range(1, n + 1):
        d = datetime.datetime.combine(today - datetime.timedelta(days=i), datetime.time(6, 10), JAKARTA)
        pts.append({"uuid": f"run{i}", "type": "WORKOUT", "value": None, "unit": None, "date_from": utc(d), "date_to": utc(d + datetime.timedelta(minutes=60)), "source_id": WATCH, "recording_method": "automatic", "workout": {"type": "RUNNING", "distance_m": 8000}})
    return pts


def all_ids(table, uid):
    """Every id of a person's rows, paged past PostgREST's 1,000-row cap."""
    out, off = [], 0
    while True:
        page = admin("GET", f"/rest/v1/{table}?user_id=eq.{uid}&select=id&order=id&limit=1000&offset={off}")[1]
        out += [r["id"] for r in page]
        if len(page) < 1000:
            return out
        off += 1000


def populate(tok, uid):
    call("POST", "/functions/v1/ingest", {"points": runs(), "final": True}, tok)
    fn("prologue", {"action": "complete"}, tok)
    call("POST", "/rest/v1/todos", {"user_id": uid, "title": "Call landlord", "category": "life", "size": "M", "kind": "plain"}, tok)
    call("POST", "/rest/v1/habits", {"user_id": uid, "name": "Walk", "verified": True, "rule": {"type": "steps_min", "steps": 5000}}, tok)
    now = datetime.datetime.now(datetime.timezone.utc)
    fn("trial", {"trial": "pushups", "client_id": str(uuid.uuid4()), "value": 24, "duration_s": 60, "confidence": 0.9}, tok)
    fn("focus", {"client_id": str(uuid.uuid4()), "tag": "study", "planned_min": 3, "started_at": (now - datetime.timedelta(minutes=20)).isoformat(), "ended_at": (now - datetime.timedelta(minutes=17)).isoformat(), "interruptions": []}, tok)
    start = today - datetime.timedelta(days=40)
    call("POST", "/rest/v1/inn_stays", {"user_id": uid, "start_date": str(start), "end_date": str(start + datetime.timedelta(days=4))}, tok)


# ---- export -------------------------------------------------------------------------------------------------------
tokA, uidA, emailA = new_user()
populate(tokA, uidA)
tokB, uidB, _ = new_user()
populate(tokB, uidB)

st, _ = call("POST", "/functions/v1/export", {}, None)
check("export needs a signed-in user", st == 401)
st, ex = fn("export", {}, tokA)
check("export works", st == 200 and "tables" in ex)
_, listing = admin("GET", "/rest/v1/rpc/user_data_tables") if False else call("POST", "/rest/v1/rpc/user_data_tables", {}, token=SERVICE, key=SERVICE)
names = {t["table_name"] for t in listing}
check("the export covers exactly the tables the database says hold user data", set(ex["tables"]) == names)
check("it includes tables from every milestone", {"profiles", "events", "xp_ledger", "habits", "todos", "inn_stays", "trial_results", "focus_sessions", "user_classes", "user_achievements", "consents", "sources"} <= set(ex["tables"]))


def key_of(t):
    return next(x["key_column"] for x in listing if x["table_name"] == t)


check("a table that hangs off another (event links) is exported too", "event_links" in names and all("pk_columns" in t and t["pk_columns"] for t in listing))
check("every table exports exactly the person's rows", all(len(ex["tables"][t]) == len(rows(t, uidA, key_of(t))) for t in names))
check("the export has real content", len(ex["tables"]["events"]) >= 14 and len(ex["tables"]["trial_results"]) == 1 and ex["tables"]["profiles"][0]["display_name"] == "Tester")
check("and names the account", ex["user"]["id"] == uidA and ex["user"]["email"] == emailA)
flat = json.dumps(ex)
check("none of another person's rows is in it", uidB not in flat)
check("it says Treasury is exported on the phone", "Treasury" in ex["note"] and not any("treasur" in t for t in ex["tables"]))

# ---- a history longer than one page exports completely and without repeats -------------------------------------------------------
tokD, uidD, _ = new_user()
bulk = [{"user_id": uidD, "xp": 1, "reason": f"bulk {i}", "at": "2026-11-01T00:00:00Z", "grant_key": f"bulk:{i}"} for i in range(2500)]
st, _ = admin("POST", "/rest/v1/rested_grants", bulk)
check("2,500 rows were written for the paging check", st in (200, 201) and len(all_ids("rested_grants", uidD)) == 2500)
st, big = fn("export", {}, tokD)
exported = [g["id"] for g in big["tables"]["rested_grants"]]
db_ids = all_ids("rested_grants", uidD)
check("the export has every row once: no repeats and none missing across pages", st == 200 and len(exported) == 2500 and len(set(exported)) == 2500 and set(exported) == set(db_ids))

# ---- Inn: ending a stay early ------------------------------------------------------------------------------------------
stay = rows("inn_stays", uidA)[0]
st, _ = call("PATCH", f"/rest/v1/inn_stays?id=eq.{stay['id']}", {"end_date": stay["start_date"]}, tokA)
check("a stay can be ended early, even below the 3-day minimum", rows("inn_stays", uidA, "user_id", f"&id=eq.{stay['id']}")[0]["end_date"] == stay["start_date"])
st, _ = call("PATCH", f"/rest/v1/inn_stays?id=eq.{stay['id']}", {"end_date": str(datetime.date.fromisoformat(stay["start_date"]) + datetime.timedelta(days=60))}, tokA)
check("but cannot be stretched past the yearly limit", rows("inn_stays", uidA, "user_id", f"&id=eq.{stay['id']}")[0]["end_date"] == stay["start_date"])
st, _ = call("POST", "/rest/v1/inn_stays", {"user_id": uidA, "start_date": str(today), "end_date": str(today)}, tokA)
check("a new stay still needs the minimum length", st >= 400)
st, _ = call("PATCH", f"/rest/v1/inn_stays?id=eq.{rows('inn_stays', uidB)[0]['id']}", {"end_date": str(today - datetime.timedelta(days=100))}, tokA)
check("and nobody can change another person's stay", rows("inn_stays", uidB)[0]["end_date"] != str(today - datetime.timedelta(days=100)))

# ---- per-source deletion --------------------------------------------------------------------------------------------------
st, r = fn("source", {"action": "delete", "kind": "fitbit"}, tokB)
check("an unknown source is refused", st == 400)
st, r = fn("source", {"action": "delete", "kind": "strava"}, tokB)
check("a source that is not connected is not found", st == 404)
before_a = {t: len(rows(t, uidA, key_of(t))) for t in ("events", "xp_ledger", "habits")}
xp_b = sum(x["awarded_xp"] for x in rows("xp_ledger", uidB))
check("B has XP from Apple Health to begin with", xp_b > 0)
st, r = fn("source", {"action": "delete", "kind": "healthkit"}, tokB)
check("deleting Apple Health removes its events and recomputes", st == 200 and r["deleted"] is True and r["events"] >= 14 and r["projected"] is True)
check("withdrawing the source also withdraws its consent, so connecting again asks again", all(c["revoked_at"] for c in rows("consents", uidB) if c["kind"] == "healthkit"))
check("the source row is gone", not [s for s in rows("sources", uidB) if s["kind"] == "healthkit"])
check("no Apple Health event is left", not [e for e in rows("events", uidB) if e["kind"] in ("workout", "steps", "sleep")])
running = [x for x in rows("xp_ledger", uidB) if x["skill_id"] == "running"]
check("the XP and running skill that came from it are gone", sum(x["awarded_xp"] for x in running) == 0)
check("their Trial and focus data (another source) is untouched", len(rows("trial_results", uidB)) == 1 and len(rows("focus_sessions", uidB)) == 1)
check("another person's data is untouched", {t: len(rows(t, uidA, key_of(t))) for t in ("events", "xp_ledger", "habits")} == before_a)
st, r = fn("source", {"action": "delete", "kind": "healthkit"}, tokB)
check("deleting it again is a clean not-found", st == 404)

st, r = fn("source", {"action": "delete", "kind": "app"}, tokB)
check("deleting the app's own source removes Trials and focus sessions", st == 200 and not rows("trial_results", uidB) and not rows("focus_sessions", uidB))
check("and the capability they gave", not rows("capability_signals", uidB))
check("and their events", not [e for e in rows("events", uidB) if e["kind"] in ("trial", "focus")])

# ---- delete account ---------------------------------------------------------------------------------------------------------------
tokC, uidC, emailC = new_user()
populate(tokC, uidC)
check("C has data to delete", len(rows("events", uidC)) >= 14)
st, r = fn("delete-account", {}, tokC)
check("deleting needs a typed confirmation", st == 400 and r["error"] == "confirmation_required")
st, r = fn("delete-account", {"confirm": "yes"}, tokC)
check("and the exact one", st == 400)
check("nothing was deleted by those", len(rows("events", uidC)) >= 14)
st, r = call("POST", "/functions/v1/delete-account", {"confirm": "DELETE"}, None)
check("it needs a signed-in user", st == 401)

# a session that signed in long ago cannot delete the account: it has to sign in again first
def sql(q):
    return subprocess.run(["docker", "exec", "supabase_db_relife", "psql", "-U", "postgres", "-At", "-c", q], capture_output=True, text=True).stdout.strip()


sql(f"update auth.users set last_sign_in_at = now() - interval '3 hours' where id = '{uidC}'")
st, r = fn("delete-account", {"confirm": "DELETE"}, tokC)
check("an old sign-in is refused, and says to sign in again", st == 403 and r["error"] == "reauth_required" and r["within_minutes"] == 10)
check("nothing was deleted by the refusal", len(rows("events", uidC)) >= 14 and rows("profiles", uidC, "id"))
st, r = call("POST", "/auth/v1/token?grant_type=password", {"email": emailC, "password": "correct-horse-battery"})
check("signing in again works", st == 200 and "access_token" in r)
tokC = r["access_token"]
receipts_before = int(sql("select count(*) from public.account_deletions") or 0)
st, r = fn("delete-account", {"confirm": "DELETE"}, tokC)
check("the account is deleted and nothing remains", st == 200 and r["deleted"] is True and r["remaining"] == 0)
_, lst = call("POST", "/rest/v1/rpc/user_data_tables", {}, token=SERVICE, key=SERVICE)
left = {t["table_name"]: len(rows(t["table_name"], uidC, t["key_column"])) for t in lst}
check("every table is empty for them", all(v == 0 for v in left.values()))
st, _ = admin("GET", f"/auth/v1/admin/users/{uidC}")
check("the login is gone", st == 404)
receipts = sql("select id_hash from public.account_deletions order by deleted_at desc limit 1")
check("a receipt was kept: one new row, a hash with no trace of the id", int(sql("select count(*) from public.account_deletions") or 0) == receipts_before + 1 and len(receipts) == 64 and uidC.replace("-", "") not in receipts)
st, r = call("GET", "/rest/v1/account_deletions", None, tokA)
check("and nobody signed in can read the receipts", st in (401, 403) or r == [])
st, _ = fn("export", {}, tokC)
check("the old session no longer works", st == 401)
check("A and B are untouched", {t: len(rows(t, uidA, key_of(t))) for t in ("events", "xp_ledger", "habits")} == before_a and rows("profiles", uidB, "id"))

sys.exit(1 if failed else 0)
