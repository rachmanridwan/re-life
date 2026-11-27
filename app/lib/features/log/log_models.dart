import '../../core/cache/projection_models.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';

enum LogFilter { all, verified, self, body, mind }

extension LogFilterLabel on LogFilter {
  String get label => switch (this) {
    LogFilter.all => 'All',
    LogFilter.verified => 'Verified',
    LogFilter.self => 'Self-logged',
    LogFilter.body => 'Body',
    LogFilter.mind => 'Mind & craft',
  };
}

/// One line in the activity log. Sleep stages of a night and each day's steps are single rows.
class LogRowData {
  const LogRowData({
    required this.key,
    required this.icon,
    required this.title,
    required this.meta,
    required this.xp,
    required this.tier,
    required this.held,
    required this.eventIds,
    required this.skillIds,
    required this.family,
    required this.when,
  });

  final String key;
  final ReIconId icon;
  final String title;
  final String meta;
  final double xp;

  /// S, A, B or C. For a night of sleep: the least trusted segment.
  final String tier;
  final bool held;
  final List<String> eventIds;
  final Set<String> skillIds;
  final String family;
  final DateTime when;

  bool get isSelf => tier == 'C';

  /// One self-reported entry that is not held can be upgraded with a proof link.
  bool get canUpgrade => isSelf && !held && eventIds.length == 1;

  String get tierLabel => switch (tier) {
    'S' => 'Sensor',
    'A' => 'Platform',
    'B' => 'Proof · in review',
    _ => 'Self',
  };
}

class LogDayData {
  const LogDayData(this.date, this.label, this.rows);
  final DateTime date;
  final String label;
  final List<LogRowData> rows;
}

String dayLabel(DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(DateTime(day.year, day.month, day.day)).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const mo = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${wd[day.weekday - 1]} ${day.day} ${mo[day.month - 1]}';
}

const _tierOrder = ['S', 'A', 'B', 'C'];
String _worstTier(Iterable<String> tiers) => tiers.reduce(
  (a, b) => _tierOrder.indexOf(a) >= _tierOrder.indexOf(b) ? a : b,
);

/// Builds the activity log from the cache.
///
/// Hidden: metric samples (never fetched) and duplicates merged into a better event. Held events are
/// shown, badged "Needs a check". [skills] limits the log to those skills ("See all" from a Breakdown).
List<LogDayData> buildLog(
  ProjectionData d, {
  LogFilter filter = LogFilter.all,
  Set<String>? skills,
  int days = cacheDays,
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  final since = DateTime(
    clock.year,
    clock.month,
    clock.day,
  ).subtract(Duration(days: days - 1));
  final xpByEvent = <String, double>{};
  for (final l in d.ledger) {
    if (l.eventId != null)
      xpByEvent[l.eventId!] = (xpByEvent[l.eventId!] ?? 0) + l.awardedXp;
  }
  final boundary = d.rule(['sleep', 'night_boundary_hours'], 12).toInt();

  final rows = <LogRowData>[];
  final nights = <String, List<EventRecord>>{};
  for (final e in d.events) {
    if (e.merged || e.kind == 'metric') continue;
    if (e.kind == 'sleep') {
      final k = _dateKey(e.start.toLocal().subtract(Duration(hours: boundary)));
      (nights[k] ??= []).add(e);
      continue;
    }
    rows.add(_single(d, e, xpByEvent));
  }
  for (final segs in nights.values) {
    segs.sort((a, b) => a.start.compareTo(b.start));
    final total = segs.fold<double>(0, (a, e) => a + e.minutes);
    final wake = segs
        .map((e) => e.end)
        .reduce((a, b) => a.isAfter(b) ? a : b)
        .toLocal();
    final onset = segs.first.start.toLocal();
    rows.add(
      LogRowData(
        key: 'night-${segs.first.id}',
        icon: ReIconId.sleep,
        title: 'Sleep',
        meta: '${formatDuration(total)} · in bed ${formatClock(onset)}',
        xp: segs.fold(0, (a, e) => a + (xpByEvent[e.id] ?? 0)),
        tier: _worstTier(segs.map((e) => e.tier)),
        held: segs.every((e) => e.holdReason != null),
        eventIds: [for (final e in segs) e.id],
        skillIds: const {'sleep'},
        family: d.skillInfo('sleep').family,
        when: wake,
      ),
    );
  }

  bool keep(LogRowData r) {
    if (r.when.isBefore(since)) return false;
    if (skills != null && !r.skillIds.any(skills.contains)) return false;
    return switch (filter) {
      LogFilter.all => true,
      LogFilter.verified => !r.isSelf,
      LogFilter.self => r.isSelf,
      LogFilter.body => r.family == 'body',
      LogFilter.mind => r.family == 'mind' || r.family == 'craft',
    };
  }

  final byDay = <DateTime, List<LogRowData>>{};
  for (final r in rows.where(keep)) {
    final w = r.when.toLocal();
    (byDay[DateTime(w.year, w.month, w.day)] ??= []).add(r);
  }
  final order = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final day in order)
      LogDayData(
        day,
        dayLabel(day, clock),
        byDay[day]!..sort((a, b) => b.when.compareTo(a.when)),
      ),
  ];
}

const cacheDays = 90;

String _dateKey(DateTime t) =>
    '${t.year}-${twoDigits(t.month)}-${twoDigits(t.day)}';

LogRowData _single(
  ProjectionData d,
  EventRecord e,
  Map<String, double> xpByEvent,
) {
  final activity = e.activity;
  final skill = activity == null ? null : d.skillInfo(activity);
  final start = e.start.toLocal();
  final held = e.holdReason != null;
  late String title;
  late String meta;
  switch (e.kind) {
    case 'steps':
      title = 'Steps';
      meta = '${formatInt((e.quantity['steps'] as num?) ?? 0)} steps';
    case 'mindful':
      title = 'Mindfulness';
      meta = '${formatClock(start)} · ${formatDuration(e.minutes)}';
    default:
      title =
          skill?.name ??
          _pretty((e.quantity['workout_type'] as String?) ?? e.kind);
      final km = (e.quantity['distance_km'] as num?)?.toDouble();
      meta = [
        formatClock(start),
        formatDuration(e.minutes),
        if (km != null && km > 0) '${km.toStringAsFixed(1)} km',
      ].join(' · ');
  }
  if (held) meta = '$meta · ${_holdText(e.holdReason!)}';
  return LogRowData(
    key: e.id,
    icon: e.kind == 'steps' ? ReIconId.walking : skillIcon(activity),
    title: title,
    meta: meta,
    xp: xpByEvent[e.id] ?? 0,
    tier: e.tier,
    held: held,
    eventIds: [e.id],
    skillIds: {?activity},
    family: skill?.family ?? 'body',
    // Steps are a whole-day bucket: place it on the day it covers, not the instant it ended.
    when: e.kind == 'steps'
        ? DateTime(start.year, start.month, start.day, 23, 59)
        : start,
  );
}

String _pretty(String s) {
  final t = s.toLowerCase().replaceAll('_', ' ');
  return t.isEmpty ? 'Activity' : t[0].toUpperCase() + t.substring(1);
}

String _holdText(String reason) => switch (reason) {
  'unmapped_activity' => 'no skill for this activity',
  'steps_per_day' => 'unusually many steps',
  'running_pace' => 'pace too fast to be real',
  'cycling_speed' => 'speed too high to be real',
  'skill_hours_per_day' => 'more hours than a day allows',
  'zone4_without_hr' => 'high effort without heart rate',
  _ => 'needs a check',
};
