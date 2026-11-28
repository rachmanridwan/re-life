# Legal drafts

These are **drafts for the owner and counsel**. They describe what ReLife does today, in plain language, so a
lawyer has something accurate to correct instead of a blank page. They are not legal advice and not approved
wording (AGENTS.md: legal wording is the owner's call).

## How it works
- `terms.md`, `privacy.md` and `medical.md` are the **single source**. Edit them here.
- `python3 tool/gen_legal.py` turns them into `app/lib/l10n/legal_strings.dart`, which the app shows
  (Settings, the sign-up screen, the Privacy center). CI fails if the generated file is out of date
  (`python3 tool/gen_legal.py --check`).
- Format: `# Title`, a `Version:` line, a summary paragraph, then `## Section` headings with paragraphs and `- ` bullets.
  Lines starting with `>` are **notes to counsel**: they stay in these files and are never shown in the app.
- When the wording changes, change the `Version:` line. The app records which version each person agreed to,
  and a new version asks them again.

## What counsel needs to decide (collected from the notes)
1. **Minimum age.** The product plan says 17+; Indonesian law treats anyone under 18 as a child, and the data
   protection law requires parental or guardian consent for a child's data. The drafts say 18. (DECISIONS O38)
2. **Indonesian language.** Indonesian law requires agreements with Indonesian parties to be in Indonesian.
   An Indonesian version of all three documents is needed before launch in Indonesia; the English one can sit beside it.
3. **Data protection officer and contact.** Health data is "specific personal data"; large-scale processing of it may require appointing one.
4. **Transfer to Singapore.** Confirm the safeguards the law asks for when data leaves Indonesia, and what to tell users.
5. **Retention in backups.** The drafts promise deletion from backups within a stated number of days. The real number depends on the hosting plan.
6. **Limits of liability and governing law.** Confirm what is enforceable against consumers.
7. **Response times.** The drafts promise time limits for answering rights requests and telling people about a breach, as the law is understood. Confirm the numbers.
8. **Specific wording for health consent.** The app asks for health consent separately from the terms. Confirm the exact words.
