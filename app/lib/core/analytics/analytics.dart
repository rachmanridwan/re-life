import 'dart:math';

// Product analytics (ROADMAP M10, TECH_SPEC §8): counts and categories only. No health value, no money value,
// no name, no email, no free text, no location. Everything an event may carry is declared below, and anything
// else is refused: in tests and debug builds loudly (so a careless call fails CI), in release by dropping the
// event. Nothing is sent unless the person turned analytics on in Settings (off by default), and the id that
// goes with an event is a random one for this install, never the account id.

/// What an event property may hold.
sealed class PropRule {
  const PropRule();
  bool accepts(Object? v);
}

/// One of a short, fixed list of words.
class OneOf extends PropRule {
  const OneOf(this.values);
  final Set<String> values;
  @override
  bool accepts(Object? v) => v is String && values.contains(v);
}

class Flag extends PropRule {
  const Flag();
  @override
  bool accepts(Object? v) => v is bool;
}

/// A small whole number within a range (a step number, a chapter).
class IntBetween extends PropRule {
  const IntBetween(this.lo, this.hi);
  final int lo;
  final int hi;
  @override
  bool accepts(Object? v) => v is int && v >= lo && v <= hi;
}

enum AnalyticsEvent {
  appOpened,
  screenViewed,
  trainingChapter,
  trialTaken,
  focusSessionFinished,
  syncFinished,
  exportRequested,
  sourceDeleted,
}

/// The screens an event may name. Anything else is reported as 'other'. Treasury screens are deliberately
/// absent (AGENTS rule 5: the Treasury never leaves the phone, and that includes the fact of using it).
const screenNames = {
  'welcome',
  'sign_up',
  'log_in',
  'create_character',
  'equip_gear',
  'import_history',
  'reveal',
  'prologue_complete',
  'status',
  'breakdown',
  'skill',
  'log',
  'quests',
  'new_habit',
  'settings',
  'privacy_center',
  'inn',
  'classes',
  'class',
  'achievements',
  'patch_notes',
  'trials',
  'trial_run',
  'focus',
  'training',
  'training_chapter',
  'legal',
  'other',
};

final Map<AnalyticsEvent, Map<String, PropRule>> analyticsSchema = {
  AnalyticsEvent.appOpened: {},
  AnalyticsEvent.screenViewed: {'screen': const OneOf(screenNames)},
  AnalyticsEvent.trainingChapter: {
    // not chapter 6: clearing it needs an expense
    'chapter': const IntBetween(1, 5),
    'action': const OneOf({'cleared', 'skipped'}),
  },
  // which Trial, never its result
  AnalyticsEvent.trialTaken: {
    'trial': const OneOf({'pushups', 'plank', 'cooper'}),
    'accepted': const Flag(),
  },
  AnalyticsEvent.focusSessionFinished: {
    'verified': const Flag(),
    'length': const OneOf({'under_5', '5_to_15', '15_to_30', 'over_30'}),
  },
  AnalyticsEvent.syncFinished: {'ok': const Flag()},
  AnalyticsEvent.exportRequested: {},
  AnalyticsEvent.sourceDeleted: {
    'kind': const OneOf({'healthkit', 'github', 'wakatime', 'strava', 'app'}),
  },
};

String eventName(AnalyticsEvent e) => switch (e) {
  AnalyticsEvent.appOpened => 'app_opened',
  AnalyticsEvent.screenViewed => 'screen_viewed',
  AnalyticsEvent.trainingChapter => 'training_chapter',
  AnalyticsEvent.trialTaken => 'trial_taken',
  AnalyticsEvent.focusSessionFinished => 'focus_session_finished',
  AnalyticsEvent.syncFinished => 'sync_finished',
  AnalyticsEvent.exportRequested => 'export_requested',
  AnalyticsEvent.sourceDeleted => 'source_deleted',
};

/// A property or value that is not allowed. Never carries the value itself, so it cannot leak into a log.
class AnalyticsViolation implements Exception {
  const AnalyticsViolation(this.message);
  final String message;
  @override
  String toString() => 'AnalyticsViolation: $message';
}

/// Throws [AnalyticsViolation] unless [props] are exactly what the schema allows for [event].
void validateAnalytics(AnalyticsEvent event, Map<String, Object?> props) {
  final rules = analyticsSchema[event]!;
  for (final k in props.keys) {
    if (!rules.containsKey(k))
      throw AnalyticsViolation(
        '${eventName(event)}: property "$k" is not allowed',
      );
  }
  for (final e in rules.entries) {
    if (!props.containsKey(e.key))
      throw AnalyticsViolation('${eventName(event)}: "${e.key}" is missing');
    if (!e.value.accepts(props[e.key]))
      throw AnalyticsViolation(
        '${eventName(event)}: "${e.key}" has a value that is not allowed',
      );
  }
}

/// Where accepted events go. The real one (PostHog, once the owner has a key) is a small adapter.
abstract class AnalyticsSink {
  void send(String name, Map<String, Object> props, String installId);
}

class NoopAnalyticsSink implements AnalyticsSink {
  @override
  void send(String name, Map<String, Object> props, String installId) {}
}

class Analytics {
  Analytics({
    required this.sink,
    required this.enabled,
    required this.installId,
    this.strict = false,
  });
  final AnalyticsSink sink;
  final bool Function() enabled;
  final String Function() installId;

  /// Tests and debug builds: a violation throws. Release: it is dropped.
  final bool strict;

  int dropped = 0;

  void track(AnalyticsEvent event, [Map<String, Object?> props = const {}]) {
    try {
      validateAnalytics(event, props);
    } on AnalyticsViolation {
      dropped++;
      if (strict) rethrow;
      return;
    }
    if (!enabled()) return;
    sink.send(eventName(event), {
      for (final e in props.entries) e.key: e.value!,
    }, installId());
  }
}

String newInstallId([Random? r]) {
  final rnd = r ?? Random.secure();
  return List.generate(
    16,
    (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// A screen name for a route path, from the fixed list.
String screenFor(String path) {
  final p = path.split('?').first;
  if (p == '/' || p.isEmpty) return 'status';
  const exact = {
    '/welcome': 'welcome',
    '/signup': 'sign_up',
    '/login': 'log_in',
    '/create': 'create_character',
    '/equip': 'equip_gear',
    '/import': 'import_history',
    '/reveal': 'reveal',
    '/prologue-complete': 'prologue_complete',
    '/log': 'log',
    '/quests': 'quests',
    '/habit/new': 'new_habit',
    '/settings': 'settings',
    '/privacy': 'privacy_center',
    '/inn': 'inn',
    '/classes': 'classes',
    '/achievements': 'achievements',
    '/patch-notes': 'patch_notes',
    '/trials': 'trials',
    '/focus': 'focus',
    '/training': 'training',
  };
  if (exact.containsKey(p)) return exact[p]!;
  const prefixes = {
    '/attribute/': 'breakdown',
    '/skill/': 'skill',
    '/class/': 'class',
    '/patch-notes/': 'patch_notes',
    '/trials/': 'trial_run',
    '/training/': 'training_chapter',
    '/legal/': 'legal',
  };
  for (final e in prefixes.entries) {
    if (p.startsWith(e.key)) return e.value;
  }
  return 'other';
}
