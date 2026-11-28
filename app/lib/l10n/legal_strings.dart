/// DRAFT legal text for ReLife. Written in plain language from what the app actually does, so the owner and
/// counsel have something accurate to edit. It is NOT approved legal wording (AGENTS.md: ask the owner before
/// legal wording). Bump `LegalVersions` in core/legal when the text changes, so consent is asked again.
class LegalSection {
  const LegalSection(this.heading, this.body);
  final String heading;
  final String body;
}

class LegalDocument {
  const LegalDocument(this.title, this.summary, this.sections);
  final String title;
  final String summary;
  final List<LegalSection> sections;
}

abstract final class LegalStrings {
  static const draftBanner =
      'Draft for legal review. This text describes how ReLife works today. It is not final legal wording.';

  static const terms = LegalDocument(
    'Terms of use',
    'The rules for using ReLife, in plain words.',
    [
      LegalSection(
        'What ReLife is',
        'ReLife turns data from your phone, watch and connected accounts into a game-style character sheet. It is a self-improvement and tracking tool for adults.',
      ),
      LegalSection(
        'Who can use it',
        'You must be at least 17 years old and able to agree to these terms. One account is for one person.',
      ),
      LegalSection(
        'Your account',
        'You are responsible for your login. Tell us if someone else has used it. You can delete your account at any time from Settings, Privacy center.',
      ),
      LegalSection(
        'Honest data',
        'Stats move only on verified data. Entries you type in yourself are shown as self-reported and never change your stats. Trying to fake sensor data, GPS, the camera Trials or focus sessions can lead to results being rejected or an account being limited.',
      ),
      LegalSection(
        'Not medical advice',
        'ReLife is not a medical device and gives no medical advice. Read the medical disclaimer before you start any exercise programme.',
      ),
      LegalSection(
        'Treasury',
        'Treasury is a private notebook on your phone. It is not financial, tax or investment advice, and the Treasury score is only a rough guide.',
      ),
      LegalSection(
        'Changes and ending',
        'We may change the app and these terms. If a change matters, we will ask you to agree again. We may suspend an account that breaks these terms. You may stop using ReLife at any time.',
      ),
      LegalSection(
        'Limits of responsibility',
        'The app is provided as it is. To the extent the law allows, we are not responsible for losses that come from using it or from data it gets wrong.',
      ),
      LegalSection(
        'Contact',
        '[Owner to add: company name, address, support email, governing law.]',
      ),
    ],
  );

  static const privacy = LegalDocument(
    'Privacy policy',
    'What we collect, why, where it lives, and how you control it.',
    [
      LegalSection(
        'Who we are',
        '[Owner to add: company name, address and data-protection contact.]',
      ),
      LegalSection(
        'What we collect',
        'Account: your email and sign-in details. Character: name, avatar, focus goals, birth year and sex if you give them (only to compare you with age and sex norms). Health and activity: workouts, steps, sleep, mindful minutes, heart-rate, HRV and VO2max read from Apple Health, only for the categories you allow. Connected accounts you choose to link. Trials: a push-up count or plank time, and for the 12-minute run the GPS route, which is checked and thrown away. Focus sessions: when the app left the foreground. Your to-dos, habits and quests.',
      ),
      LegalSection(
        'Health data',
        'Health data is sensitive. We ask for your separate consent before reading it. It is used only to calculate your stats, never to show you advertising and never sold. You can turn a source off or delete its data at any time.',
      ),
      LegalSection(
        'Treasury stays on your phone',
        'Money entries, budgets, goals and bills are stored only on your phone, in a file encrypted with a key held in the iOS Keychain. They are never sent to our servers and never used in your stats. Because the key stays on the phone, a new phone starts with an empty Treasury unless you export your data first.',
      ),
      LegalSection(
        'Camera and location',
        'The camera is used on your phone to count push-ups and time a plank. Pictures are analysed in memory and are not saved or sent. Location is read only while the app is open during the 12-minute run.',
      ),
      LegalSection(
        'Where it is kept',
        'Your data is stored with our cloud provider in Singapore, encrypted at rest and in transit. [Owner and counsel: confirm this satisfies the Indonesian Personal Data Protection law for transfers.]',
      ),
      LegalSection(
        'Who sees it',
        'Only you. We use service providers to run the app (hosting, sign-in). They process data for us and may not use it for their own purposes. We do not sell data and we do not use advertising or tracking SDKs.',
      ),
      LegalSection(
        'How long we keep it',
        'We keep your data while your account exists. When you delete your account, your data on our servers is deleted with it.',
      ),
      LegalSection(
        'Your rights',
        'In Settings, Privacy center you can see your raw activity, delete the data of any connected source, export everything we hold about you (a JSON file and a CSV of your activity), export or erase your Treasury on the phone, and delete your account.',
      ),
      LegalSection('Children', 'ReLife is for people aged 17 and over.'),
      LegalSection(
        'Changes',
        'If we change this policy in a way that matters, we will tell you in the app and ask you to agree again.',
      ),
    ],
  );

  static const medical = LegalDocument('Medical disclaimer', 'ReLife is not a doctor.', [
    LegalSection(
      'Not medical advice',
      'ReLife shows numbers from your own data to help you notice patterns and build habits. It does not diagnose, treat or prevent any condition, and it is not a substitute for a doctor.',
    ),
    LegalSection(
      'Talk to a doctor first',
      'If you have a health condition, are pregnant, are returning from injury or have not exercised for a long time, talk to a doctor before you start a programme or take a Trial. Stop at once and seek help if you feel pain, dizziness or shortness of breath.',
    ),
    LegalSection(
      'The Trials',
      'The push-up, plank and 12-minute run Trials are hard efforts. Do them only if you are healthy enough, warm up, and choose a safe place. You do them at your own risk.',
    ),
    LegalSection(
      'Numbers are estimates',
      'Ratings compare you with published averages for age and sex. Sensors, the camera and GPS can be wrong. A VO2max from a 12-minute run is an estimate.',
    ),
    LegalSection(
      'Emergencies',
      'If you think you are having a medical emergency, call your local emergency number. Do not use this app.',
    ),
  ]);
}
