# ReLife — Build Roadmap

Version 0.1 · 24 Nov 2026 · For: coding agent + owner
Each milestone ends with a demo build on TestFlight (from M3 on). A milestone is done when every acceptance criterion passes. Sizes are rough (S ≤ 3 days, M ≤ 1 week, L ≤ 2 weeks of agent work).

---

## M0 — Foundations (M)
- Flutter app shell (iOS), Riverpod, go_router, drift, flavors (dev/prod).
- Design system: tokens, fonts (Inter, Space Grotesk, JetBrains Mono), 55-icon set, buttons, inputs, badges, progress, cards, tab bar — matching the canvas Components page.
- Supabase project, migrations scaffold, RLS baseline, CI (format, analyze, tests).
- Seed loader for `config/`.

**Accept:** app builds and runs on a device; component gallery screen matches the canvas; `supabase db reset` seeds rules v1; CI green.

**Status (2026-11-27): built; two criteria wait on the owner.**
- Done and verified: iOS app with `dev`/`prod` flavors builds (simulator, and release with `--no-codesign`); runs on the iPhone 17 simulator. Gallery mirrors every section of the canvas Components page (verified by screenshot). 22 tests and `flutter analyze` pass. `supabase db reset` seeds rules v1; `supabase test db` passes (RLS on every public table, v1 present).
- Blocked on the owner: running on a **physical device** (needs `APPLE_TEAM_ID` / signing); **CI green** (needs a git remote and a push; workflow is in `.github/workflows/ci.yml` but has not run); a **cloud Supabase project** (only local so far).
- Not in M0 by design: Riverpod/go_router beyond the shell, Supabase client wiring (fails loudly via `AppEnv.requireSupabase()` when first needed), real cache tables.

## M1 — Auth + data ingestion (L)
- Email / Apple / Google auth; profile; consent screens (terms, privacy, per-source health consent).
- HealthKit connect, permission rationale, denied-permission flow.
- History import (≤ 365 days) and incremental sync (background delivery + on open).
- Event normalization, tiers, source whitelist, `wasUserEntered` handling, dedupe, plausibility holds.
- GitHub + WakaTime connectors (server-side OAuth). Strava optional.

**Accept:** a test account with Apple Watch data imports history; manual-entry samples land as tier C; duplicate workouts from two sources are merged; events visible in an admin query.

**Status (2026-11-27): in progress.**
- Done, verified locally: schema + RLS (pgTAP), ingestion engine (26 node tests: tiers, normalization, dedupe, holds), `ingest` Edge Function with an end-to-end script (`tool/e2e_ingest.py`) that checks the acceptance rules: manual entry lands as tier C, non-whitelisted source is tier C, impossible pace is held, a duplicate workout is merged, clients cannot forge events, disconnecting deletes the source's events. App: email auth, Apple/Google (browser OAuth), consent, Welcome / Sign up / Log in / Equip gear / Import screens, HealthKit reader, chunked resumable history import and incremental sync, denied/empty-permission help. 48 app tests.
- Not done: GitHub + WakaTime (+ Strava) connectors (need OAuth client IDs), native HealthKit background delivery, native VO2max / workout heart-rate read, Apple/Google provider setup in Supabase, any run on a physical iPhone with real Watch data. The "test account with Apple Watch data imports history" criterion therefore remains unverified.

**Deferred to owner (decision #44):** placeholders exist, nothing more is built until the owner picks them up.
- [ ] GitHub, WakaTime, Strava connectors (server-side OAuth; needs client IDs). App shows "Soon".
- [ ] Native HealthKit background delivery (Swift observer queries). App syncs on open/manual for now.
- [ ] Native reads the `health` package lacks: VO2max, workout average heart rate (feeds AGI capability and intensity).
- [ ] Apple / Google sign-in provider setup in Supabase + redirect allow-list.
- [ ] M1 acceptance "test account with Apple Watch data imports history" on a physical iPhone.

## M2 — Rules engine + progression (L)
- TypeScript engine: XP formula, soft cap, skill/character curves, attribute formulas (measured + earned + WIL), decline (grace, max drop, floor), Inn, Rested XP, task XP cap.
- Versioned rules; full recompute from ledger when version changes.
- Daily pg_cron job; golden tests against `simulation/`.

**Accept:** golden tests match simulation outputs within ±1 level/point; property test proves tier C never changes attributes; changing a weight in rules v2 and recomputing updates all projections.

**Status (2026-11-27): engine and server side built and verified locally.**
- Engine (`supabase/functions/_shared/engine/`): XP formula, soft cap, skill and character curves, measured / earned / WIL attributes, decline (grace, max drop, soft floor), Inn, newcomer boost, Rested XP pool, task XP cap, capability aging, explainable snapshots. Versioned rules with validation; deterministic full recompute.
- Golden tests vs `simulation/` (levels exact; AGI within 1e-10, Inn 0.29, tolerance is +-1); properties: tier C never changes attributes, skills, levels or character level, at the projection, the ingestion and the full normalize -> ingest -> project level (seeded random cases incl. held, merged-away and manual points); a rules-v2 weight change recomputes projections; a year of data projects in ~70 ms. 73 engine tests.
- Database: projection tables (RLS read-own, no client writes), atomic `apply_projection`, Inn limits from rules, pgTAP tests. `recompute` Edge Function (user / all / daily, batched with a time budget) and a 15-minute pg_cron job. The last upload of a sync refreshes the projection immediately (`final: true`). `tool/e2e_recompute.py` proves the acceptance flow against the real local stack, including rules v2 recompute, rejection of an invalid rules version, atomic writes and daily idempotency.
- Not in M2 (inputs are wired, tables arrive later): to-dos and habit checks (M4), credentials (v1.5), capability norm tables and Trial signals (M6), classes (M7). Cron needs the function URL and key in Vault when deployed.
- **Needs owner decisions:** DECISIONS O15 to O20 (device bonus, Rested XP, HR zones and Rhythm, walking double count, sleep window, unrated). Defaults are neutral so the golden numbers do not move.

## M3 — Core screens (L)
Status window, attribute breakdown, skill detail, activity log (filters, upgrade-with-proof), level-up modal, empty/loading/error/sync states.

**Accept:** screens match the canvas; every attribute number on the breakdown is traceable to events/signals; works offline from cache.

**Status (2026-11-27): built; verified in tests and locally.**
- Screens: status window (character card, radar and attribute tiles with unrated / at-risk notes, skills with verified and ghost bars, gear), attribute Breakdown, skill detail, activity log (day groups, five filters, sleep per night, steps per day, held badge, "Upgrade with proof"), level-up modal, sync strip, skeleton / empty / error states, four-tab shell, minimal Settings. Rendered with real fonts and checked against the five canvas files; deviations are listed in decision #60.
- Server: Breakdown parts that reconcile, event shares that add up to E90, level bounds, `attach-proof`.
- Verified: 86 app tests (cache is atomic and survives a failing network; Status paints from the cache offline; every event listed on a Breakdown resolves to a cached row and the parts sum to raw; log grouping and filters; level-up never on first sync and never after a rules-driven drop; sign-out wipes the cache), 80 engine tests, `tool/e2e_proof.py` (owner-only, tier C only, not held or merged, half XP, review queue) and the earlier e2e scripts.
- Not verified on a device: on a physical iPhone with real Watch data (deferred M1 item) and VoiceOver walk-through of the new screens.

## M4 — Quests, habits, to-dos (M)
Quest generation + auto-completion, verified/manual habits, WIL adherence, to-do categories/sizes/kinds, task XP bar and cap, linked tasks (PR merged → close).

**Accept:** a verified sleep habit checks itself next morning; a plain to-do adds task XP but no attribute change; a linked GitHub task closes on merge.

**Status (2026-11-27): built; verified.**
- Engine: verified habit checks, quest planning and progress, linked-task closure, Rested grants; 21 new engine tests including a property that self-reported events never change any of it.
- Server: habits, checks, quests and to-dos with RLS and guard triggers; automation stored atomically with the projection; `refresh` function. `tool/e2e_m4.py` (38 checks) proves the three acceptance criteria: a verified sleep habit checks itself the next morning (WIL adherence rises), a plain L to-do adds exactly 50 task XP with no skill or attribute change, a linked task closes when a verified PR arrives and awards its size bonus; plus the forgery attempts.
- App: Quests tab (Quests / Habits / To-do), New habit screen (only iOS-verifiable checks), add-to-do sheet, task XP bar on Status and in To-do; cache v3. 98 app tests.
- Real GitHub closure waits for the deferred connector. Trial quests and focus-session habits are M6. Proof to-dos are not offered yet.

## M5 — Prologue + Training (M)
Welcome, sign up/log in, create character, equip gear, history import moment, stat reveal, Prologue complete; Training hub (6 chapters, any order, skippable), coach marks, chapter checklists, rewards, instant placement results; First Quests; replay from Settings. All copy in string files (voice still open).

**Accept:** a new user can finish Prologue + all Training chapters in one session (~15 min); first verified XP appears in the first session; skipping Training lands on the status window with chapters available in Settings; First Quests complete from real data.

**Status (2026-11-27): built. Chapters 2 and 3 went live with M6 (decision #67).**
- Server: `prologue` and `training` functions with once-only rewards, cosmetics, class catalog and target class, First Quests, onboarding gate data. `tool/e2e_m5.py` (48 checks): first verified XP in the first session, the Prologue completed twice gives one boost and one set of grants, a replay grants nothing, chapter conditions come from real rows, First Quests complete from ingested data and never from typed entries.
- App: splash, Create character, Equip, Import, Reveal, Prologue complete, Training hub, chapter intros, checklists, rewards, finale with the Before / Now table, coach marks on the real Status screen, Training chip, Replay in Settings. 18 onboarding tests: skipping Training lands on Status, a mid-Prologue relaunch is sent back to the Prologue, locked chapters cannot be opened, a server refusal is shown.
- "6 of 6 in one session" is true since M9: chapter 6 now has its three steps (a to-do, an expense, opening the privacy centre).

## M6 — Trials + focus sessions (L)
Push-up and plank Trials (on-device pose detection, no video stored), Cooper 12-min GPS Trial, capability signals + norm lookup, focus sessions with foreground verification, optional Shield (if entitlement approved).

**Accept:** push-up count within ±1 of manual count on 10 test sessions; Cooper result produces a VO₂max estimate and AGI capability; leaving the app > 30 s twice marks a focus session unverified.

**Status (2026-11-28): built; the on-device checks below are the owner's.**
- Server: `trial` and `focus` functions that re-check every submission (confidence, rep rate, GPS speed and gaps, 7-day cooldown, interruptions, overlaps), set the tier and write results, events and capability signals; norm tables for push-ups, plank and VO2max in the rules; a watch VO2max rates AGI; Cooper completes Touch grass; Training chapters 2 and 3 clear only against real rows. 29 new engine tests (133 in all), pgTAP for the new tables, `tool/e2e_m6.py` (65 checks).
- App: Trials hub, push-up and plank (camera, Apple Vision) and Cooper (GPS) runs, focus sessions with a lifecycle tracker, Trials and Focus entries on the Quests tab, Training chapters 2 and 3 on the checklist, offline cache (schema v5). Rep counting, plank timing, interruption tracking and GPS recording are pure and tested on synthetic sequences; the screens are tested with fake camera and GPS sources. iOS simulator build passes.
- Found and fixed a real M4/M5 bug: the live fetch never asked for habits, quests, to-dos, onboarding state, Training progress, cosmetics or classes (decision #81). `test/core/remote_live_test.dart` now exercises the real remote.
- **Owner, on a device:** push-up count within +-1 of a manual count on 10 sessions; a real 12-minute run; camera and location permission prompts. `TODO(owner)` markers in `pose_source.dart` and `gps_source.dart`.
- **Not built:** the distraction Shield (needs Apple's Family Controls entitlement); the resting-HR Trial (no norm table, O28).

## M7 — Classes, achievements, patch notes (M)
Class families/specializations/ranks, dormant logic, build planner, achievements catalog + displayed title, weekly patch notes.

**Accept:** failing a rank requirement for 14 days marks it dormant and it reactivates when met; achievements never change stats; patch notes list real buffs/nerfs with reasons.

**Status (2026-11-29): built.**
- Server: class ranks with the 14-day dormant rule (Inn days pause it), Hybrid and Rare classes, a 30-entry achievements catalog that only unlocks titles, weekly patch notes with real buffs and nerfs and their reasons (built after late syncs have had time to arrive, rebuilt until opened, frozen once read), and database guards for the main class, the displayed title and opening a note. 37 new engine tests (174 in all, including the glue file that writes to the database, run against a fake one) including "failing a rank requirement for 14 days marks it dormant and it reactivates when met", "achievements never change a stat" and "typed-in data earns no class"; `tool/e2e_m7.py` (39 checks, including "late data changes an unopened note and never an opened one") on the real stack.
- App: Classes (rank ladder, build planner showing each requirement against your numbers and, for a dormant class, what wakes it first, set main class, aim for a class), Achievements (with the title picker), Patch notes (list, unread marker, one page per week), shortcuts and the title line on Status. Offline cache schema v6.
- Not built: the "Read your first patch notes" First Quest (O31); the two CEFR achievements (credential vault, v1.5).

## M8 — Treasury (M)
Manual log with keypad, categories, payment methods, budgets, savings goals, dashboard, Treasury score, SQLCipher storage, never synced raw.

**Accept:** Treasury data unreadable from the app's DB file without the Keychain key; no transaction rows exist server-side.

**Status (2026-11-29): built.**
- Storage: a separate SQLCipher file per account, key in the Keychain. Tests prove the accept line: the file is unreadable without the key (plain open fails, wrong key fails, no plaintext or SQLite header in the bytes), and no server table, function or catalog exists for Treasury (pgTAP `treasury_not_on_server`, plus a source scan that fails if the sync, cache, auth or health code ever mentions Treasury).
- App: the Treasury tab (spent, budget left, savings rate, Treasury score with its breakdown, budgets, goals with the emergency fund in months, bills with "mark paid", recent entries, month browsing), the keypad Add/Edit/Delete screen with categories, payment methods and a day, all entries, and screens for budgets, savings goals and recurring bills. 64 new tests. A Treasury locked on another phone (a restored backup) gets a plain explanation and a clean restart instead of a dead tab. Training chapter 6 gets its expense step from the local file.
- Not built: auto-logging (so the label stays "Self-tracked"), export and erase (M9, which must also delete `treasury-<uid>.sqlite` and forget its key when an account is deleted), currency choice.
- Owner, on a device: confirm the Keychain key survives an app restart and is not restored to another phone.

## M9 — Privacy, settings, legal (M)
Privacy center (raw events, per-source delete, export, delete account), settings, notifications, Inn check-in, medical disclaimer, privacy policy + terms screens, App Store health/privacy declarations. Legal review of UU PDP consent and data transfer (owner arranges).

**Accept:** export contains all user data; delete account removes server data and recomputes nothing left behind; App Store privacy labels complete.

**Status (2026-11-29): built; legal wording and store submission are the owner's.**
- Server: `export` (everything the database lists as the person's data), `source` (delete one source and what came from it, then recompute), `delete-account` (typed confirmation, Vault secrets, auth user, then a check that nothing remains); Inn stays can be ended early. pgTAP proves every user table cascades from the account; `tool/e2e_m9.py` (40 checks, including a 2,500-row table exported without repeats) proves the export matches the database table for table, a source delete recomputes, and a deleted account leaves nothing behind and cannot export again.
- App: Settings (account, local reminders, links), the Privacy center (what lives where, per-source delete, export JSON and CSV, export or erase Treasury, delete account with a typed word), the Inn screen and a Status banner, and Terms, Privacy and Medical screens (readable before sign-up). Cache v7. iOS privacy manifest in the bundle.
- `docs/APP_STORE_PRIVACY.md`: the privacy label, health rules and review checklist, ready for the owner.
- **Owner:** counsel review of the legal drafts (UU PDP: separate health consent, transfer, retention), publish the policy URL, fill in App Store Connect, the encryption export question; on a device, check the notification and account-deletion flows.

## M10 — Beta hardening (M)
Analytics events (no health/finance values), Sentry, performance (status window < 1 s from cache), accessibility pass (Dynamic Type, VoiceOver), TestFlight beta.

**Accept:** crash-free sessions ≥ 99% in beta; VoiceOver can complete the Prologue.

**Status (2026-11-29): built; the beta itself waits on the owner (`docs/BETA.md`).**
- Performance: tested on a heavy cache, Status well under 1 s. Accessibility: every main screen at Dynamic Type 2.0, tap targets, labels, contrast; the Prologue completed through the accessibility tree.
- Analytics: eight events, closed property lists, opt-in, install id not the account id. Sentry: opt-in, scrubbed. Account deletion now needs a recent sign-in and leaves an anonymous receipt (`docs/ACCOUNT_DELETION.md`).
- Owner: Apple account and TestFlight, production Supabase, Sentry DSN, analytics provider (O41), counsel review (O36), a real-phone pass. The 99% figure can only be measured once testers use a build.

## v1.5 (after beta)
Treasury auto-logging (share-sheet OCR, then email parsing), credential vault + bonus, AI comprehension checks, home-screen widget.

## v2
Android (Health Connect, app-usage INT/WIL, notification expense logging), bank aggregation, Premium, hybrid classes complete.

## Research tasks to run early (agent, in parallel with M0–M1)
1. HealthKit: confirm data types, `wasUserEntered`, background delivery from Flutter.
2. GitHub / WakaTime / Strava API terms and endpoints.
3. ML Kit pose detection on iOS via Flutter; on-device performance.
4. FamilyControls entitlement process.
5. Gmail restricted-scope requirements vs. forwarding-address approach; which Indonesian banks/e-wallets send transaction emails.
6. Norm tables to encode in `config/norms/` (Cooper VO₂max, ACSM push-ups/plank, resting HR, HRV).
