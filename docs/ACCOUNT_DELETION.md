# Account deletion: how it works and why

**Is it doable in the app?** Yes, and it is built: Settings → Privacy center → Delete my account. Apple requires
this (App Review 5.1.1(v)): an app that lets people create an account must let them delete it inside the app.

## What happens, step by step
1. **Typed confirmation.** The person types `DELETE`. This protects against a stray tap; it is not a security control.
2. **Recent sign-in.** The server refuses unless the person signed in within `rules.account.delete_reauth_minutes`
   (10). Otherwise the app asks for the password (email accounts) or tells Apple/Google users to sign in again.
   This is the real security control: a stolen phone that is already unlocked, or a stolen session token, cannot delete the account.
3. **Server deletion** (`delete-account` Edge Function, service role, only after the auth server confirms the session):
   - delete the person's secrets in the Vault (OAuth tokens: not covered by a cascade);
   - delete the auth user; every one of the person's tables cascades from it (pgTAP proves this for every table, including tables added later);
   - **verify**: count the person's rows in every table; if any remain, answer an error instead of claiming success;
   - write a **receipt**: a one-way hash of the account id and a time, nothing else, so a deletion can be shown to have happened without keeping anything about the person.
4. **Phone wipe.** Only after the server says "deleted": the Treasury file and its Keychain key, the cache and sync cursor, scheduled reminders. Each step runs on its own, and the app always ends signed out.

## Why in this order
- The phone is wiped **after** the server, never before: a network failure must not leave a person with a wiped phone and a live account.
- Re-authentication comes **before** anything is touched, so a refused request changes nothing.
- The receipt is written **last** and is best effort: it never turns a successful deletion into an error.

## Threats considered
| Threat | Defence |
|---|---|
| Someone with the unlocked phone, or a stolen session, deletes the account | Recent sign-in required; typed confirmation; server checks the session with the auth server |
| A retried or replayed request deletes it later | Needs the exact confirmation word and a recent sign-in each time |
| Deletion half-happens | Cascade is one database operation per table set; the function verifies zero rows remain and fails loudly; the phone is wiped only after success |
| Data survives in places the cascade misses | The export and deletion use the database's own list of user tables (a test fails if a table is neither listed nor deliberately global); Vault secrets are removed explicitly |
| A deleted person's data is still readable | The login is gone, old tokens fail (`export` with an old token answers 401; tested) |
| A dispute: "I deleted my account" | The anonymous receipt (hash and time) |
| Treasury stays on the phone after deletion | The app erases the file and forgets the key; with no key the file is unreadable anyway |

## What deletion does not (yet) cover
- **Server backups** keep deleted data for a while. The privacy policy needs a retention sentence with the real number (counsel + hosting plan).
- **Sign in with Apple**: Apple expects the app to revoke the Apple token through its REST API when the account is deleted. This needs the Apple client secret from the owner's Apple setup (`TODO(owner)` in `delete-account`).
- **Connected services** (GitHub, WakaTime, Strava) will need their tokens revoked at the provider when those connectors are built.
- **Confirmation email** ("your account was deleted"): needs the email provider set up (owner).
- **A grace period** (a few days where deletion can be undone) is not built. Apple allows it if the person is told clearly. It protects against regret and against an attacker, but it keeps the data longer, which sits badly with a privacy promise. Left as a decision (DECISIONS O39).

## Where to look
- `supabase/functions/delete-account/index.ts`, `supabase/migrations/20261129000900_privacy.sql`, `…001000_account_deletions.sql`
- `app/lib/features/privacy/privacy_center_screen.dart`, `privacy_providers.dart` (`wipeThisPhone`)
- Tests: `supabase/tests/privacy.test.sql`, `tool/e2e_m9.py`, `app/test/features/privacy_screens_test.dart`
