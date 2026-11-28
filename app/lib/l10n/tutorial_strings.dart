/// All Prologue and Training copy lives here (ROADMAP M5), so it can be reviewed, reworded or
/// translated in one place. Voice (DECISIONS O5, default): the System speaks for events and
/// numbers; "Future You" (a generic older self at level 99) speaks for story beats.
abstract final class TutorialStrings {
  static const futureYou = 'Future You';
  static const futureYouLevel = '99';

  // Create character
  static const createTitle = 'Create your character';
  static const createNameLabel = 'Character name';
  static const createAvatar = 'Avatar';
  static const createGoals = 'What do you want to grow?';
  static const createGoalsHint =
      'This shapes your first quests. It never limits what counts.';
  static const createContinue = 'Continue';

  // Reveal
  static const revealTitle = 'Your stats are in.';
  static String revealBody(int level, String xp) =>
      'Your past activity already counts: $xp XP · Level $level.';
  static const revealEmptyBody =
      'We did not find past activity to count yet. Everything you do from here counts.';
  static const revealUnratedTitle = 'Unrated stats unlock with Trials';
  static const revealUnratedBody =
      'A Trial or a wearable reading rates what is still empty. Trials arrive in a coming update.';
  static const revealContinue = 'Continue';

  // Prologue complete
  static const doneTitle = 'Prologue complete';
  static String doneSubtitle(int level) =>
      'Level $level · your character is ready';
  static const doneRewards = 'REWARDS';
  static const doneTitleReward = 'Title: Prologue Complete';
  static const doneTitleRewardMeta = 'A cosmetic title for your profile';
  static const doneFrameReward = 'Founding frame';
  static const doneFrameRewardMeta = 'Profile border, cosmetic';
  static const doneBoostReward = '2× XP for 7 days';
  static const doneBoostRewardMeta =
      'On skill and character XP. It never changes your attributes.';
  static String doneRestedReward(String pool) => 'Rested XP pool: $pool';
  static const doneRestedRewardMeta = 'Saved up for later';
  static const doneTrainingTitle = 'Training · quick chapters';
  static const doneTrainingMeta = 'any order';
  static const doneStart = 'Start Training · ~10 min';
  static const doneSkip = 'Skip to my status window';

  // Training hub
  static const hubTitle = 'Training';
  static const hubFutureYou =
      '"Do them in any order. Each one takes a couple of minutes."';
  static const hubFirstQuests = 'FIRST QUESTS · NO DEADLINE';
  static const hubSkip = 'Skip training · replay any time in Settings';
  static const hubFinish = 'Finish Training';
  static const hubLater = 'Arrives with';

  // Chapters
  static const chapters = <int, ChapterCopy>{
    1: ChapterCopy(
      title: 'Status tour',
      lesson: 'Read your character sheet',
      speech:
          'This is the sheet I wish I had at your age. Numbers up top are earned, not typed in. Take a quick look around.',
      learn: 'What measured and earned stats are, and what the grey bar means',
      doIt: 'A short tour of your real status window',
      reward: 'Rested XP',
      minutes: 1,
    ),
    2: ChapterCopy(
      title: 'Prove it',
      lesson: 'A push-up Trial',
      speech: 'Some stats need proof. A Trial measures you on the spot.',
      learn: 'How a Trial rates a measured stat',
      doIt: 'A one-minute push-up Trial',
      reward: 'Rested XP',
      minutes: 1,
    ),
    3: ChapterCopy(
      title: 'Lock in',
      lesson: 'A 2-minute focus session',
      speech: 'Focus is the one thing a phone cannot fake.',
      learn: 'How focus sessions verify study and craft',
      doIt: 'A 2-minute focus session',
      reward: 'Rested XP',
      minutes: 2,
    ),
    4: ChapterCopy(
      title: 'Make it automatic',
      lesson: 'Set up a verified habit',
      speech:
          "Motivation fades by Thursday. Systems don't. Let's set one up that checks itself, so you can't lie to it, and it can't lie to you.",
      learn: 'Why WIL only moves on verified habits',
      doIt: 'Set up one habit that checks itself from your data',
      reward: 'Rested XP + "Autopilot" badge',
      minutes: 2,
    ),
    5: ChapterCopy(
      title: 'Pick a path',
      lesson: 'Choose a target class',
      speech:
          'A class is where all this is heading. You can change your mind; the numbers do not care.',
      learn: 'How classes come from your top skills and attributes',
      doIt: 'Choose the class you are aiming for',
      reward: 'Rested XP',
      minutes: 1,
    ),
    6: ChapterCopy(
      title: 'Gear & data',
      lesson: 'To-dos and your data',
      speech:
          'Small tasks count too, just not as stats. Add one and see where it lands.',
      learn: 'What plain to-dos do and what they never do',
      doIt: 'Add a to-do',
      reward: 'Rested XP',
      minutes: 1,
    ),
  };

  static const introLearn = "YOU'LL LEARN";
  static const introDo = "YOU'LL DO";
  static const introReward = 'REWARD';
  static const introStart = 'Start chapter';
  static const introSkip = 'Skip this chapter';

  // Status tour (chapter 1)
  static const tourSteps = <TourStep>[
    TourStep(
      'This is your level',
      'Level and XP come from verified activity only. The bar fills as you earn.',
    ),
    TourStep(
      'Measured and earned',
      'Indigo stats are measured against real standards. Teal stats come from effort and consistency. Tap any of them for the full breakdown.',
    ),
    TourStep(
      'Black, not grey',
      'On each skill, black is verified XP. Grey is what you logged yourself: it is shown, but it never counts.',
    ),
  ];
  static const tourNext = 'Next';
  static const tourDone = 'Got it';
  static const tourSkip = 'Skip';

  // Checklist
  static const checklistTitle = 'Checklist';
  static const checklistNote =
      'Steps tick themselves when the app sees them happen.';
  static const checklistClaim = 'Claim chapter reward';
  static const checklistTrialOpen = 'Open Trials';
  static const checklistTrialDo = 'Finish a push-up Trial';
  static const checklistFocusOpen = 'Open Focus';
  static const checklistFocusDo = 'Finish a focus session';
  static const checklistHabitOpen = 'Open Habits';
  static const checklistHabitPick = 'Pick a verified check';
  static const checklistHabitCreate = 'Save the habit';
  static const checklistClassPick = 'Choose a target class';
  static const checklistTodoAdd = 'Add a to-do';
  static const checklistExpenseLog = 'Log an expense';
  static const checklistLater =
      'Opening the privacy center arrives with its feature.';
  static const checklistHabitDone =
      '"Done here. Tonight it checks itself. That one is a First Quest."';

  // Reward
  static String rewardCleared(int n) => 'CHAPTER $n CLEARED';
  static const rewardBack = 'Back to Training';
  static const rewardRested = 'Rested XP pool';
  static const rewardBadge = 'Badge: Autopilot';
  static const rewardLine =
      "I didn't get to 99 by trying harder. I got there by making it boring.";

  // Finale
  static String finaleTag(int done, int total) =>
      'TRAINING COMPLETE · $done / $total';
  static String finaleTitle(String? cls, int level) => cls == null
      ? 'You placed at\nLevel $level'
      : 'You placed as\nRookie $cls, Lv $level';
  static const finaleSub =
      'Placed from your history plus what you did in Training';
  static const finaleFutureYou =
      "That's training. Every number up there is real, and every one of them can move. Your First Quests are waiting. From here, you're writing it.";
  static const finaleReward = '"Placed" profile frame';
  static const finaleRewardMeta =
      '+ Rested XP · 2× XP boost for the first 7 days';
  static const finaleStart = 'Start playing';
  static const finaleReplay = 'Replay training any time from Settings.';

  // First Quests (display names come from the server; these are the previews before Training ends)
  static const firstQuestPreview = <(String, String)>[
    ('Pass your first habit check', 'Automatically, once your habit has data'),
    ('Touch grass', 'A verified 20-minute walk or run'),
    ('First 7-day streak', 'Any verified activity'),
  ];
}

class ChapterCopy {
  const ChapterCopy({
    required this.title,
    required this.lesson,
    required this.speech,
    required this.learn,
    required this.doIt,
    required this.reward,
    required this.minutes,
  });
  final String title;
  final String lesson;
  final String speech;
  final String learn;
  final String doIt;
  final String reward;
  final int minutes;
}

class TourStep {
  const TourStep(this.title, this.body);
  final String title;
  final String body;
}
