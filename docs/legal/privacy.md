# Privacy policy

Version: draft-2026-11-29

What we collect, why, where it lives, how long we keep it, and how you stay in control.

> NOTE FOR COUNSEL: Plain-language draft written from what the app does today. Please check it against UU PDP (Law 27 of 2022) and its implementing rules: lawful basis and explicit consent for specific personal data (health), data subject rights and time limits, breach notification, cross-border transfer, retention, whether a data protection officer is required, and any registration duties. Article numbers and time limits below are marked [VERIFY] where I am not sure of them.

## The short version
- Your health and activity data is used only to calculate your stats. It is never used for advertising and never sold.
- Treasury (your money notes) is stored only on your phone, encrypted. It never reaches our servers.
- You can see your data, export all of it, delete any connected source, and delete your whole account, inside the app.
- We ask for your consent before reading health data, separately from agreeing to the terms, and you can withdraw it at any time.
- There are no advertising or tracking tools in the app.

## Who we are
[Owner to add: company name, registered address, email for privacy questions, and the name or role of the data protection contact or officer.]

## What we collect, and why
- **Account.** Your email address and how you sign in (email and password, Apple or Google). We use it to run your account, keep it secure and contact you about it.
- **Your character.** The name you choose, an avatar colour, up to three focus goals, a target class, your main class and a displayed title. It is what you see on your character sheet.
- **Birth year and sex (optional).** Used only to compare your results with published averages for your age and sex. If you leave them out, we use neutral defaults. We never use weight, BMI or body fat.
- **Health and activity from Apple Health.** Only the categories you allow: workouts, steps, sleep, mindful minutes, resting heart rate, heart-rate variability and VO2max. We read them to work out your skills, attributes and level. We never write to Apple Health.
- **Connected accounts (when available).** Activity from services you choose to connect, such as GitHub, WakaTime or Strava. We keep their access tokens in a protected vault, never in your export.
- **Trials.** Push-ups and plank: a count or a time, and how sure the camera was. The camera picture is analysed on your phone and thrown away at once; it is never saved or sent. 12-minute run: the GPS route is sent so we can check the distance and speed, then discarded. We keep only the distance, the time, an estimated VO2max and your rating.
- **Focus sessions.** The skill, the length, and when the app left the screen, so we can tell whether you stayed focused.
- **Habits, to-dos, quests, achievements and patch notes.** The things you create and what the app works out from your verified data.
- **Your time zone.** So that your "day" starts and ends where you are.
- **Treasury.** Entries, categories, budgets, goals and bills you type in. They are stored only on your phone (see below).
- **Reminders.** If you turn them on, they are scheduled on your phone. We do not collect anything for them.
- **Crash and usage information (only if you allow it).** This is switched off until you turn it on in Settings ("Help improve ReLife"), and you can turn it off again at any time. It contains no health or money values, no names and no email address, and nothing about your Treasury: only counts of what was used (for example, that a Trial was taken) and crash reports with the error type and where it happened. It is tied to a random number made for this installation, not to your account, and the number is deleted when you turn the setting off.

## Why we may use it (legal basis)
We use your data on the basis of your consent, and because we need it to provide the app you asked for. Health data is specific personal data: we ask for your explicit consent, separately, before we read it. We may also use limited data to keep the service secure and to meet legal duties.

> NOTE FOR COUNSEL: Please confirm the bases under UU PDP and the exact wording of the separate health consent.

## Health data
Health data is sensitive. We use it only to calculate your stats and to show you your own history. We do not use it for advertising, marketing, profiling for third parties, or any other purpose, and we never sell or share it for those purposes. You can turn a source off, or delete everything that came from it, at any time. Deleting a source also withdraws your consent for it.

## Treasury stays on your phone
Treasury is kept in an encrypted file on your phone. The key is held in the iOS Keychain and never leaves your phone. We cannot see, recover or restore it. It is not part of any backup we hold, and it never affects your stats. A new or lost phone starts with an empty Treasury unless you exported it first. Erasing Treasury, or deleting your account, deletes the file and its key.

## Who we share data with
- **Service providers (processors)** who help us run the app, for example our database and hosting provider (Supabase, in Singapore), and the sign-in providers you choose (Apple, Google). If you allow crash or usage reports, the provider of that service. They may use your data only to provide their service to us, under written terms.
- **Authorities**, only when the law requires it.
- We do not sell your data, rent it or give it to data brokers or advertisers.

> NOTE FOR COUNSEL: Please complete the list of processors once the services are chosen, and confirm whether data processing agreements are in place.

## Where your data is kept
Your data on our servers is stored with our hosting provider in Singapore, encrypted in transit and at rest. Data stored on your phone stays on your phone.

> NOTE FOR COUNSEL: Please confirm what the law requires for transfer outside Indonesia (the receiving country's level of protection, or an agreement or consent) and what we must tell users.

## How long we keep it
- While your account exists, we keep the data needed to run it.
- When you delete your account, your data on our servers is deleted straight away. We keep one record that an account was deleted: a one-way code made from the account number and the time, with no name, email or data.
- Copies in our backups are removed within [N] days. Server logs are kept for [N] days.
- A route you ran during the 12-minute Trial is not kept at all.
- You can delete a connected source, or your Treasury, whenever you like.

## How we protect it
- Everything is encrypted in transit, and encrypted at rest on our servers.
- Every table is protected so that you can read only your own rows. Results that affect your stats are written only by our server, which re-checks them.
- Treasury is encrypted on your phone with a key in the iOS Keychain.
- Deleting your account needs a recent sign-in and a typed confirmation.
- We limit who can access production systems.
- If a breach puts your data at risk, we will tell you and the authority within the time the law sets [VERIFY: 3 x 24 hours].

## Your rights, and how to use them
You can do all of these in the app, in Settings, Privacy center:
- See your data: your raw activity and everything we hold.
- Get a copy: export everything as a JSON file, plus your activity as a CSV, and export your Treasury as CSV files on your phone.
- Correct it: edit your name, goals and profile; entries you typed can be changed or deleted.
- Delete it: delete one source's data, erase your Treasury, or delete your whole account.
- Withdraw consent: disconnect a source, or turn off health access in iOS Settings.
- Ask questions, object to how we process data, ask us to limit it, or complain: write to [privacy contact]. We will answer within [N days; VERIFY: the law's time limit for access and withdrawal requests].
You may also complain to the data protection authority [name: owner and counsel to confirm].

## Automatic calculations
Your skills, attributes, level, class and Treasury score are calculated automatically from your data using published rules. They are for your own information. We do not use them to make decisions that have legal or similarly significant effects on you. You can see how each number was made in the app.

## Children
ReLife is for people aged 18 and over. We do not knowingly collect data from children. If you think a child has an account, tell us and we will delete it.

## Changes
If we change this policy in a way that matters, we will tell you in the app and ask you to agree again. The version you agreed to is recorded.

## Contact
[Owner to add: privacy contact name or role, email, postal address.]
