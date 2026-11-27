# ReLife

Your real life as an MMORPG character sheet. Stats come from verified data only.
Read `AGENTS.md` and `docs/` first.

## Setup
1. `cp .env.example .env` and fill in keys (owner provides). Server-side only; never bundled into the app.
2. `git remote add origin https://github.com/rachmanridwan/re-life.git`
3. Build iOS on macOS with Xcode.

## App (`app/`)
```
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # drift code
flutter test && flutter analyze
flutter run --flavor dev                                    # component gallery
flutter build ios --flavor prod --release --no-codesign
```
Optional Supabase values: see `app/env/README.md`.

## Backend (`supabase/`)
```
supabase start -x studio,imgproxy,vector,logflare,edge-runtime,realtime,storage-api,mailpit,postgres-meta,supavisor
supabase db reset        # applies migrations, seeds rules v1
supabase test db         # RLS baseline + seed checks
```
After editing `config/rules/*.json`: `python3 tool/gen_seed.py`. After editing the canvas icon set:
`python3 tool/gen_icons.py`.

## Test fixtures
`node tool/gen_app_fixture.mjs` regenerates `app/test/fixtures/projection_sample.json` from the real rules engine, so the app tests read exactly the shape the server produces. Local end-to-end checks: `tool/e2e_ingest.py`, `tool/e2e_recompute.py`, `tool/e2e_proof.py` (see their headers).
