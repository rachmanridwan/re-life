# Beta plan (M10)

What is built, what the owner must do to open the beta, and how "crash-free sessions ≥ 99%" gets measured.

## What the app does for the beta
- **Speed.** Status paints from the cache with a heavy account (a year of events) in well under the 1 s target
  (`app/test/perf_test.dart` fails the build above 800 ms for the read and 1 s for the whole window).
- **Accessibility.** Every main screen is checked at Dynamic Type 2.0 (no overflow), for tap target size, labels and
  contrast, and the Prologue is completed using only the accessibility tree, the way VoiceOver does
  (`a11y_test.dart`, `a11y_prologue_test.dart`).
- **Crash reports (Sentry).** Only if a DSN is set at build time **and** the person turned on "Help improve ReLife" in
  Settings (off by default). No user, no request, no device name, no screenshots, no HTTP bodies, breadcrumbs reduced
  to navigation and lifecycle with no data, error texts dropped (the error type and stack trace stay). Takes effect on the next launch.
- **Usage counts.** Eight events (`app/lib/core/analytics/analytics.dart`), each with a closed list of allowed
  properties. A property that is not on the list throws in tests and debug builds, and the event is dropped in release.
  No health value, money value, name, email, free text or location can be sent, and Treasury screens are reported as
  "other". The id is random per install, not the account id, and is deleted when the setting is turned off.
  Today the sink does nothing: events go nowhere until the owner adds an analytics provider.

## Owner steps to open the beta
1. **Apple Developer Program** account and the app record in App Store Connect (bundle id `id.co.jexa.relife`, plus the
   `.dev` flavor for local builds). Signing and provisioning are the owner's.
2. **Production backend.** A production Supabase project (Singapore), run the migrations, set the function secrets
   (`SUPABASE_*`, `ACCOUNT_DELETION_PEPPER`, the Apple and Google sign-in settings), fill `app/env/prod.json` from
   `prod.example.json`. Never commit `prod.json`.
3. **Sentry.** Create a project, put its DSN in `SENTRY_DSN` in `prod.json`. Without it no crash reports exist and the
   99% number cannot be measured.
4. **Analytics provider (optional for the first beta).** Pick PostHog or similar, add a small adapter for
   `AnalyticsSink` (`analyticsSinkProvider`), set a retention period, and add the provider to the privacy policy's list
   of service providers. Until then the Settings switch controls crash reports only.
5. **Legal and store forms** (see `docs/APP_STORE_PRIVACY.md`): counsel review, public privacy-policy URL, App Privacy
   form (it now lists the two optional diagnostics rows), age rating, export compliance.
6. **TestFlight.** Build the prod flavor (`flutter build ipa --flavor prod -t lib/main.dart`), upload, add testers.
   Internal testers need no review; external testers need a short Beta App Review.
7. **On a real device**, before inviting anyone: every permission prompt reads right (Health, camera, location,
   notifications), Apple Health import works with real data, a Trial runs on the camera and GPS, a reminder fires,
   account deletion removes the account (signing in again fails), turning the usage switch on and off.

## Measuring the acceptance numbers
- **Crash-free sessions ≥ 99%.** Sentry's Release Health shows it per release (session tracking is on). It counts only
  people who allowed reports, so tell testers to turn the switch on; ask for at least 20 people over a week.
- **VoiceOver completes the Prologue.** Covered in tests. Before the beta, one person walks it with VoiceOver on a real
  phone once; note anything the test cannot hear (the order things are read in, announcements).

## Known limits
- The beta builds on iOS only. The simulator cannot test Apple Health with real data, push, or Sign in with Apple.
- Performance was measured on the cache layer in tests, not on an old phone. Check a slow device in the beta.
