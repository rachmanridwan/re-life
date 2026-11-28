# App Store privacy and health declarations (worksheet)

Prepared in M9 from what the app does today. **The owner submits these in App Store Connect and has counsel
review them** (DECISIONS O36). Nothing here is legal advice. Keep it in step with
`app/ios/Runner/PrivacyInfo.xcprivacy` and `docs/DECISIONS.md` #98.

## 1. Privacy "nutrition label" (App Privacy in App Store Connect)

No data is used for tracking and there are no advertising SDKs. Everything in the table is for **App
Functionality**, **linked to the person's account**, except the two **optional** rows at the end (crash data and
product interaction), which exist only if the person turns on "Help improve ReLife" in Settings (off by default),
are **not linked** to the account (a random install id), and are for **Analytics**.

| Apple data type | Collected? | What it is in ReLife | Where it goes |
|---|---|---|---|
| Health (Health & Fitness) | Yes | Workouts, steps, sleep, mindful minutes, resting heart rate, HRV, VO2max read from Apple Health for the categories the person allows | Our server (Supabase, Singapore) |
| Fitness | Yes | Trial results (push-up count, plank time, Cooper distance), focus sessions | Our server |
| Precise location | Yes (declared to be safe) | The GPS track of the 12-minute Cooper run is sent so the server can measure the distance, then **discarded**; only the distance is kept | Server, not stored |
| Email address | Yes | Sign-in | Our server (auth) |
| Name | Yes | The character's display name | Our server |
| User ID | Yes | Account id | Our server |
| Other user content | Yes | To-dos, habit names, notes | Our server |
| Other data types | Yes | Birth year and sex (optional, only used to compare with age and sex norms) and the device time zone | Our server |
| Crash data (Diagnostics) | Only if allowed | Error type, stack trace, app version, OS version. No user, request, device name, breadcrumbs with data, screenshots (Sentry, scrubbed on the phone) | Sentry, only when a DSN is set |
| Product interaction | Only if allowed | Counts of: app opened, screen names from a fixed list (no Treasury screens), Training chapter cleared, Trial taken (which one, accepted yes/no), focus session finished (verified, length band), sync, export, source deleted | Analytics provider, only once the owner adds one (today nothing is sent) |
| Financial info | **No** | Treasury never leaves the phone | On device only |
| Photos or video | **No** | Camera frames are analysed in memory by Apple Vision and dropped | Never stored or sent |
| Contacts, browsing, search history, purchases, advertising data | No | | |

## 2. Required-reason APIs
Declared in the app manifest: UserDefaults (CA92.1), file timestamp (C617.1), disk space (E174.1), system boot time
(35F9.1). Plugins ship their own manifests. Re-check after adding or upgrading plugins.

## 3. Health data rules (App Review 5.1.3, HealthKit)
- Health data is **not used for advertising, marketing or data mining**, and is never sold or shared with third parties.
- It is not stored in iCloud. It is read-only: the app never writes to Apple Health.
- A separate, explicit consent for health data is recorded per source (`consents.kind = 'healthkit'`) before any read.
- A clear purpose string is in Info.plist (`NSHealthShareUsageDescription`).
- A medical disclaimer is in the app (Settings, Privacy center, and the Legal screens).
- Only the HealthKit categories the app uses are requested.

## 4. Other App Review items
- **Account deletion** (5.1.1(v)): in the app, Settings, Privacy center, Delete my account. It deletes the server account and wipes the phone.
- **Sign in with Apple** is offered next to Google (4.8).
- **Camera** (`NSCameraUsageDescription`) and **location while in use** (`NSLocationWhenInUseUsageDescription`) have specific reasons in plain words. No background location.
- **Notifications**: local reminders only, asked for when the person turns one on. No push entitlement is needed.
- **Age**: 17+ (DECISIONS O12). Answer the age-rating questionnaire for "medical/treatment information: infrequent" and "unrestricted web access: no".
- **Encryption export compliance**: HTTPS and SQLCipher for Treasury. Answer `ITSAppUsesNonExemptEncryption` with counsel; likely exempt (standard encryption for data protection), but confirm whether an annual self-classification report is required. (Owner)

## 5. For the owner (not done by the agent)
1. Counsel reviews the Terms, Privacy policy and Medical disclaimer drafts (`app/lib/l10n/legal_strings.dart`) and the UU PDP points: explicit separate consent for health data, transfer to Singapore, retention, the data-protection contact.
2. Publish the privacy policy at a public URL (App Store Connect requires one) and put the same text in the app.
3. Fill in the App Privacy form from section 1; set the support URL and the age rating.
4. Complete the encryption export compliance question.
5. **Sign in with Apple and account deletion.** My understanding of Apple's guidance is that when an account that used Sign in with Apple is deleted, the app should also revoke the Apple token through Apple's REST API (it needs the app's Apple client secret). `delete-account` only removes our account. This depends on the Apple provider setup that is still yours (`TODO(owner)` in `supabase/functions/delete-account`). Confirm the current rule and wire it in.
6. **Backups.** Server backups keep deleted data for a while. Counsel should add a retention sentence to the privacy policy ("deleted data is removed from backups within N days") and you need to know the real number from your Supabase plan.
7. On a real device: confirm each permission prompt shows the right text, and that account deletion removes the account (sign in again fails).
