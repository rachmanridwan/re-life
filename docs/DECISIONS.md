# ReLife — Decisions Log & Open Questions

Update this file whenever a decision is made. Newest at the bottom of each section.

## 1. Decided

| # | Date | Decision |
|---|---|---|
| 1 | 2026-11-24 | Product: real-life stats shown as an MMORPG character sheet; personal only, no social at launch. |
| 2 | 2026-11-24 | Mobile first; product for others, not just the owner. Clean, original look with RPG mechanics. |
| 3 | 2026-11-24 | Stats must be verified. Self-reported entries go to a separate ghost bar and never affect attributes. |
| 4 | 2026-11-24 | Wearables optional but they change XP/stats (intensity bonus, capability signals, VIT cap without wearable). |
| 5 | 2026-11-24 | Six attributes with classic names: STR, AGI, VIT, INT, DEX, WIL. Max 99. Level and attributes progress at different paces. |
| 6 | 2026-11-24 | Finance is not an attribute; it is a separate private module (Treasury). |
| 7 | 2026-11-24 | Global standards apply to STR/AGI/VIT (device requirements allowed). INT/DEX/WIL use effort + consistency; standards must not block them. Credential bonus applies (max +10). |
| 8 | 2026-11-24 | Classes: real-life archetypes in MMORPG structure, modern/Gen Z naming, English, multiple classes allowed. |
| 9 | 2026-11-24 | Productivity tools included: habits, to-dos, Treasury (expense log, dashboard). |
| 10 | 2026-11-24 | Tutorial: Prologue + Placement Week with rewards; **play-ahead pacing** after the Prologue. *(Superseded by #25.)* |
| 11 | 2026-11-24 | Character level comes from total XP. |
| 12 | 2026-11-24 | A class becomes **dormant** when its attribute requirement drops. |
| 13 | 2026-11-24 | To-dos earn XP; categories decide any attribute effect. |
| 14 | 2026-11-24 | Expense auto-logging wanted (email and bank-app notifications where the platform allows). |
| 15 | 2026-11-24 | Working name: MC Maxxing. *(Superseded by #28.)* |
| 16 | 2026-11-24 | Norm tables (Cooper, ACSM, etc.) are implemented directly in the algorithm; no separate licensing step. |
| 17 | 2026-11-24 | **iOS first, Flutter.** |
| 18 | 2026-11-24 | Claude owns the progression simulation; pacing to be discussed later. |
| 19 | 2026-11-24 | A regular user reaches max level (99) in about **one year**. Attributes stay much slower than level. Curves switched to a power curve (PROGRESSION v0.2). |
| 20 | 2026-11-24 | Backend: **Supabase**. |
| 21 | 2026-11-24 | Mac available for iOS builds. **XP boost for the first week** after onboarding (casual-pace fix). |
| 22 | 2026-11-24 | Avatar (v2) is shaped by **performance only**: STR/AGI/VIT change body, INT/DEX/WIL change gear and effects, class changes outfit. User picks own base body. No body mass / fat % input. |
| 23 | 2026-11-24 | Avatar rendering: **3D**. |
| 24 | 2026-11-26 | Project name ReLife; bundle ID `id.co.jexa.relife`; repo https://github.com/rachmanridwan/re-life.git; accounts and keys are placeholders until the owner provides them. |
| 25 | 2026-11-26 | Tutorial is **Prologue + Training** (6 chapters, ~10 min, any order), finishable in one sitting; replaces Placement Week. Real-time proofs become optional First Quests. Training is skippable. Push-up Trial stays in Training. |
| 26 | 2026-11-26 | Face scan for character creation (v2): **stylized likeness** (style B). Hard rule: scan processed and deleted on device, only slider values saved. Body comes from stats only. |
| 27 | 2026-11-26 | Avatar art direction: **3D anime / video-game style, cel-shaded with outlines** (not cartoonish, not photoreal). Procedural WebGL prototype on the canvas sets the look and the slider contract; final art by a 3D artist. |
| 28 | 2026-11-27 | The product is named **ReLife** (no longer MC Maxxing). Display name, repo and docs all use ReLife. Bundle ID `id.co.jexa.relife` unchanged. |
| 29 | 2026-11-27 | **[ASSUMPTION] iOS flavors** are plain Xcode build configurations (`Debug/Profile/Release` × `dev/prod`) with schemes `dev` and `prod`, set up by script; no flavor package. Dev = `id.co.jexa.relife.dev`, "ReLife Dev"; prod = `id.co.jexa.relife`, "ReLife". Minimum iOS 15.0 (Podfile and Xcode project). Use `--flavor dev` / `--flavor prod`. |
| 30 | 2026-11-27 | **[ASSUMPTION] Local DB engine.** drift on `sqlite3` ^3 with the build hook set to `source: sqlcipher` (pubspec `hooks.user_defines`), so one engine opens the plain app DB and the encrypted Treasury DB. Treasury will be a **separate database file** with its own key (M8). `drift_flutter` is not used (it pulls the end-of-life `*_flutter_libs`). drift is pinned `<2.35` because 2.35 needs `meta ^1.18`, newer than the Flutter SDK's. Verified on the macOS host: a test asserts `PRAGMA cipher_version` is non-empty. [VERIFY on a physical iPhone and on the Linux CI host (OpenSSL) in M8] |
| 31 | 2026-11-27 | **[ASSUMPTION] Fonts** are bundled as variable TTFs (Inter, Space Grotesk, JetBrains Mono; OFL licenses in `app/assets/fonts/`); weights are set with `FontVariation('wght')`. Works offline. |
| 32 | 2026-11-27 | **[ASSUMPTION] App secrets.** The app receives only `SUPABASE_URL` and `SUPABASE_ANON_KEY`, via `--dart-define-from-file=env/<flavor>.json` (git-ignored). The root `.env` is never bundled. |
| 33 | 2026-11-27 | **[ASSUMPTION] Local Supabase** runs on ports 544xx (defaults +100) so it can coexist with other local Supabase projects. `supabase/seed.sql` is generated from `config/rules/*.json` by `tool/gen_seed.py`; CI fails if it is stale. |
| 34 | 2026-11-27 | **[ASSUMPTION] CI** is GitHub Actions on Ubuntu (format, analyze, test, generated-code and seed checks, `supabase db reset` + `supabase test db`). No macOS runner yet; **owner to decide** (billed per minute on private repos). |
| 35 | 2026-11-27 | **[ASSUMPTION] State management:** flutter_riverpod 3.x (^3.3.2; resolves under the SDK's pinned `meta`), go_router 17. |
| 36 | 2026-11-27 | **[VERIFIED] HealthKit manual-entry flag.** The Flutter `health` package (13.x) sets `recordingMethod = manual` exactly when `HKMetadataKeyWasUserEntered == true` on iOS reads; the server treats `manual` as user-entered, so such samples are tier C. The package has **no background delivery** (no `HKObserverQuery`); that needs a native Swift channel (later in M1) or sync-on-open. |
| 37 | 2026-11-27 | **[ASSUMPTION] Ingestion architecture.** The app uploads raw HealthKit points to the `ingest` Edge Function; the server alone decides tier, merges duplicates and applies holds, and is the only writer of `events` (RLS has no insert policy). The engine is pure TypeScript in `supabase/functions/_shared/engine/` (runs on Deno and Node), tested with `node --test`. `config/*.json` catalogs are seeded into `public.catalogs`; the function reads them from the DB. |
| 38 | 2026-11-27 | **[ASSUMPTION] Dedupe details.** Two events merge when they have the same skill and overlap >= `dedupe.min_overlap` (0.5) of the SHORTER event; only workouts and sleep are merged (steps and metrics are already de-duplicated by HealthKit). Winner: higher tier, then richer data, then stable ref order. Holds are judged per local day in the profile time zone; only new events in a batch get hold decisions (stored events are not re-judged until the daily recompute in M2). |
| 39 | 2026-11-27 | **[ASSUMPTION] Source whitelist** (`config/source_whitelist.json`): prefix `com.apple.health.` (iPhone and Apple Watch) plus a short list of well-known wearable apps. Every bundle ID is **[VERIFY on a real device]** before launch. |
| 40 | 2026-11-27 | **[ASSUMPTION] Apple / Google sign-in** use Supabase browser OAuth (`signInWithOAuth`, redirect `<bundle id>://login-callback`, scheme registered in Info.plist per flavor), so no native SDKs yet. Needs the providers enabled in Supabase Auth with the redirect URLs allow-listed (owner). Native Sign in with Apple can replace it later without changing the screens. |
| 41 | 2026-11-27 | **[ASSUMPTION] HealthKit read set (M1):** workouts, sleep (asleep segments), mindful minutes, resting HR, HRV (SDNN) as point samples; steps as daily buckets aligned to local midnight (id `steps:YYYY-MM-DD`; only completed days are uploaded, today's arrives tomorrow). Limits found: the `health` package does not expose **VO2max**, nor workout average heart rate; both need a small native Swift channel (AGI capability and intensity, M2/M6). Sleep arrives as stage segments; nightly totals are computed in M2. Aggregated step buckets use the placeholder source `com.apple.health.aggregate` when HealthKit reports none **[VERIFY on a device]**. |
| 42 | 2026-11-27 | **[OPEN → owner/legal]** Terms, privacy and health-consent wording are placeholders (`LegalVersions` are `draft-…`); the Apple Health usage string in Info.plist is a plain-language draft. Sign-up links to them are not wired to documents yet. |
| 43 | 2026-11-27 | **Equip gear on iOS** replaces the canvas wording "Health Connect" and "App usage access" (Android) with "Apple Health" and omits app usage (Android-only, GAME_DESIGN §5.4). GitHub, WakaTime and Strava rows show "Soon" until their server-side OAuth connectors exist (need client credentials). |

## 2. Open questions

| # | Question | Default used for the build |
|---|---|---|
| O1 | Attribute decline mechanism (GAME_DESIGN §6): grace 7 days, −2/week max, floor 60% of peak, Inn 30 days/year — OK? | Build as written |
| O2 | To-do rules (GAME_DESIGN §8): plain tasks → Task XP only (cap 100/day); proof/linked → attributes. Should on-time planned tasks count toward WIL? | No WIL effect |
| O3 | Mid-level pacing and casual pace (PROGRESSION.md §5–6) | Use v0.2 curves |
| O4 | What keeps users going after Lv 99 (prestige, seasons, attributes as the long game)? | Attributes + classes are the long game; no prestige in v1 |
| O5 | Tutorial narrative voice: Future You, System, mascot, or hybrid? Personalized ("Future Rachman")? | Hybrid, generic "Future You"; copy in string files |
| O6 | Final names: app, ranks, classes | Placeholders from GAME_DESIGN §7 |
| O7 | Supabase region (Singapore) vs. UU PDP data-transfer rules | Singapore, pending legal check |
| O8 | Launch market and persona (Indonesia, 18–30?) | As in PRD §3 |
| O9 | Dark mode for the core app | Light core, dark onboarding/tutorial (as designed) |
| O10 | Treasury email auto-logging: Gmail OAuth (restricted scope review) vs. forwarding address | Research first (ROADMAP research task 5) |
| O11 | Monetization and price | Free v1, Premium in v2, price TBD |
| O12 | Minimum age | 17+ |
| O13 | Proof review: who reviews (AI, human, both)? | AI pre-check + human sample |
| O14 | 3D avatar art source: Claude-built procedural model, open-licensed base model, AI-generated + cleanup, or hired 3D artist? | Not in v1; placeholder avatar card on status window |
