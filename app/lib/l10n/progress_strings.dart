import '../features/classes/class_logic.dart';

/// Copy for classes, achievements and patch notes.
abstract final class ProgressStrings {
  // classes
  static const classesNote =
      'A class is a family of attributes plus a skill. A rank is kept for good once earned; if its attribute or Willpower requirement is missed for 14 days in a row, it goes dormant and wakes up the day you meet it again.';
  static const noMainClass =
      'Earn a class first: reach level 10 in a skill like Running or Studying.';
  static const mainPicked = 'You chose this one.';
  static const mainAuto =
      'Your highest awake class. You can pick a different one.';
  static const plannerNote =
      'Compared with your numbers today. Skill levels never drop; the rest can.';
  static const wakeNote =
      'Meet these again and the class wakes up the same day. Keep going on the next rank in the meantime.';
  static const topRank = 'This class is at its top rank.';
  static String dormantExplain(String since) =>
      'Dormant since $since: an attribute or Willpower requirement of this rank has been missed for 14 days. The rank is kept and wakes up the day you meet it again.';

  static String rankReq(RankReq r, String skill) {
    final parts = ['$skill Lv ${r.skillLevel}'];
    if (r.attrMin != null) parts.add('attr ${r.attrMin}');
    if (r.wilMin != null) parts.add('WIL ${r.wilMin}');
    return parts.join(' · ');
  }

  static String classEvent(String e) => switch (e) {
    'earned' => 'Earned',
    'rank_up' => 'Rank up',
    'dormant' => 'Went dormant',
    'reactivated' => 'Woke up again',
    _ => e,
  };

  // achievements
  static const achievementsTitle = 'Achievements';
  static const achievementsNote =
      'Achievements are keepsakes. They unlock a title and never change a stat.';
  static const titleNone = 'No title';
  static const hiddenName = 'Hidden';
  static const hiddenHint = 'Keep going and it will show itself.';
  static const unavailable = 'Coming later';

  // patch notes
  static const patchTitle = 'Patch notes';
  static const patchEmpty =
      'Your first patch note arrives when your first full week (Monday to Sunday) is over.';
  static const quietWeek = 'A quiet week: nothing moved enough to report.';
  static String week(String start, String end) => '$start to $end';
}
