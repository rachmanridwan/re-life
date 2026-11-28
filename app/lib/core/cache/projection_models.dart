import 'dart:math' as math;
import 'dart:convert';

/// Plain, immutable views of the cached projection. Built from drift rows; screens read these.

class SkillInfo {
  const SkillInfo(this.id, this.name, this.family);
  final String id;
  final String name;
  final String family;
}

class SkillState {
  const SkillState({
    required this.skillId,
    required this.totalXp,
    required this.verifiedXp,
    required this.ghostXp,
    required this.level,
    required this.floorXp,
    required this.nextXp,
  });
  final String skillId;
  final double totalXp;
  final double verifiedXp;
  final double ghostXp;
  final int level;
  final double floorXp;
  final double? nextXp;

  /// Progress through the current level (1 at the maximum), from server-provided bounds.
  double get progress => nextXp == null
      ? 1
      : ((totalXp - floorXp) / (nextXp! - floorXp)).clamp(0.0, 1.0);

  /// Same bar including self-logged XP (the grey ghost part; it never counts).
  double get ghostProgress => nextXp == null
      ? 1
      : ((totalXp + ghostXp - floorXp) / (nextXp! - floorXp)).clamp(
          progress,
          1.0,
        );

  double? get xpLeft =>
      nextXp == null ? null : (nextXp! - totalXp).clamp(0.0, double.infinity);
}

class CharacterState {
  const CharacterState({
    required this.totalXp,
    required this.level,
    required this.floorXp,
    required this.nextXp,
    required this.restedPool,
    required this.taskXpToday,
  });
  final double totalXp;
  final int level;
  final double floorXp;
  final double? nextXp;
  final double restedPool;
  final double taskXpToday;

  double get progress => nextXp == null
      ? 1
      : ((totalXp - floorXp) / (nextXp! - floorXp)).clamp(0.0, 1.0);
}

class AttrSnapshot {
  const AttrSnapshot({
    required this.date,
    required this.attr,
    required this.effort,
    required this.capability,
    required this.raw,
    required this.shown,
    required this.peak,
    required this.floor,
    required this.reason,
  });
  final String date;
  final String attr;
  final double? effort;
  final double? capability;
  final double raw;
  final double shown;
  final double peak;
  final double? floor;
  final Map<String, dynamic> reason;

  String get kind => (reason['kind'] as String?) ?? 'unchanged';
  bool get unrated => reason['unrated'] == true;
  bool get atRisk => reason['at_risk'] == true;
  bool get inn => reason['inn'] == true;
  Map<String, dynamic>? get capabilityInfo =>
      reason['capability'] as Map<String, dynamic>?;
  List<PartLine> get parts => [
    for (final p in (reason['parts'] as List? ?? const []))
      PartLine.fromJson(p as Map<String, dynamic>),
  ];
  List<AdjustLine> get adjustments => [
    for (final a in (reason['adjustments'] as List? ?? const []))
      AdjustLine.fromJson(a as Map<String, dynamic>),
  ];
  List<Contribution> get contributing => [
    for (final c in (reason['contributing'] as List? ?? const []))
      Contribution.fromJson(c as Map<String, dynamic>),
  ];
  double? get e90 =>
      ((reason['effort_inputs'] as Map?)?['e90'] as num?)?.toDouble();
  double? get eRef =>
      ((reason['effort_inputs'] as Map?)?['e_ref'] as num?)?.toDouble();
}

class PartLine {
  const PartLine(this.key, this.label, this.weight, this.value);
  final String key;
  final String label;
  final double weight;
  final double value;
  double get contribution => weight * value;
  factory PartLine.fromJson(Map<String, dynamic> j) => PartLine(
    j['key'] as String,
    j['label'] as String,
    (j['weight'] as num).toDouble(),
    (j['value'] as num).toDouble(),
  );
}

class AdjustLine {
  const AdjustLine(this.key, this.label, this.delta);
  final String key;
  final String label;
  final double delta;
  factory AdjustLine.fromJson(Map<String, dynamic> j) => AdjustLine(
    j['key'] as String,
    j['label'] as String,
    (j['delta'] as num).toDouble(),
  );
}

class Contribution {
  const Contribution(this.skill, this.e90, this.events);
  final String skill;
  final double e90;
  final List<({String id, double e90})> events;
  factory Contribution.fromJson(Map<String, dynamic> j) =>
      Contribution(j['skill'] as String, (j['e90'] as num).toDouble(), [
        for (final e in (j['events'] as List))
          (id: (e as Map)['id'] as String, e90: (e['e90'] as num).toDouble()),
      ]);
}

class SignalInfo {
  const SignalInfo({
    required this.id,
    required this.attr,
    required this.kind,
    required this.value,
    required this.percentile,
    required this.measuredAt,
  });
  final String id;
  final String attr;
  final String kind;
  final double value;
  final double percentile;
  final DateTime measuredAt;
}

class SourceInfo {
  const SourceInfo({
    required this.id,
    required this.kind,
    required this.status,
    required this.lastSyncAt,
  });
  final String id;
  final String kind;
  final String status;
  final DateTime? lastSyncAt;
}

class EventRecord {
  const EventRecord({
    required this.id,
    required this.kind,
    required this.activity,
    required this.start,
    required this.end,
    required this.quantity,
    required this.tier,
    required this.holdReason,
    required this.merged,
    required this.proofRef,
    required this.sourceKind,
  });
  final String id;
  final String kind;
  final String? activity;
  final DateTime start;
  final DateTime end;
  final Map<String, dynamic> quantity;
  final String tier;
  final String? holdReason;
  final bool merged;
  final String? proofRef;
  final String? sourceKind;

  double get minutes =>
      (quantity['duration_min'] as num?)?.toDouble() ??
      end.difference(start).inSeconds / 60;
  bool get reviewed => quantity['reviewed'] == true;
}

class LedgerEntry {
  const LedgerEntry({
    required this.eventId,
    required this.skillId,
    required this.day,
    required this.effXp,
    required this.awardedXp,
    required this.ghostXp,
  });
  final String? eventId;
  final String skillId;
  final String day;
  final double effXp;
  final double awardedXp;
  final double ghostXp;
}

class HabitInfo {
  const HabitInfo({
    required this.id,
    required this.name,
    required this.verified,
    required this.rule,
    required this.weekdays,
    required this.createdOn,
    required this.archived,
  });
  final String id;
  final String name;
  final bool verified;
  final Map<String, dynamic>? rule;
  final List<int> weekdays;
  final String createdOn;
  final bool archived;

  String get sourceLabel => switch (rule?['type']) {
    'sleep_before' => 'Sleep data',
    'steps_min' => 'Steps',
    'workouts_per_week' => 'Workouts',
    'active_minutes' => 'Workouts',
    'mindful_min' => 'Mindfulness',
    'coding_min' => 'Coding time',
    _ => 'Self-logged',
  };
}

class HabitCheckInfo {
  const HabitCheckInfo({
    required this.habitId,
    required this.date,
    required this.passed,
    required this.source,
  });
  final String habitId;
  final String date;
  final bool passed;
  final String source;
}

class QuestInfo {
  const QuestInfo({
    required this.id,
    required this.scope,
    required this.periodStart,
    required this.periodEnd,
    required this.slot,
    required this.type,
    required this.title,
    required this.params,
    required this.target,
    required this.progress,
    required this.status,
    required this.completedOn,
  });
  final String id;
  final String scope;
  final String periodStart;
  final String periodEnd;
  final int slot;
  final String type;
  final String title;
  final Map<String, dynamic> params;
  final double target;
  final double progress;
  final String status;
  final String? completedOn;

  bool get done => status == 'done';
  double get fraction => target <= 0 ? 0 : (progress / target).clamp(0.0, 1.0);
}

class TodoInfo {
  const TodoInfo({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.kind,
    required this.skillId,
    required this.linkRule,
    required this.dueOn,
    required this.doneAt,
    required this.createdAt,
  });
  final String id;
  final String title;
  final String category;
  final String size;
  final String kind;
  final String? skillId;
  final Map<String, dynamic>? linkRule;
  final String? dueOn;
  final DateTime? doneAt;
  final DateTime createdAt;

  bool get done => doneAt != null;
  bool get isPlain => kind == 'plain';
}

/// The profile and the Prologue / Training state.
class OnboardingInfo {
  const OnboardingInfo({
    required this.displayName,
    required this.avatar,
    required this.focusGoals,
    required this.targetClassId,
    required this.prologueCompletedAt,
    required this.trainingStartedAt,
    required this.trainingBefore,
    required this.trainingFinishedAt,
    required this.trainingDismissedAt,
    required this.classes,
    this.mainClassId,
    this.displayedTitle,
  });
  final String? mainClassId;
  final String? displayedTitle;
  final String? displayName;
  final Map<String, dynamic> avatar;
  final List<String> focusGoals;
  final String? targetClassId;
  final DateTime? prologueCompletedAt;
  final DateTime? trainingStartedAt;
  final Map<String, double> trainingBefore;
  final DateTime? trainingFinishedAt;
  final DateTime? trainingDismissedAt;
  final Map<String, dynamic>? classes;

  bool get hasCharacter => (displayName ?? '').trim().isNotEmpty;
  bool get prologueDone => prologueCompletedAt != null;
  bool get trainingDone =>
      trainingFinishedAt != null || trainingDismissedAt != null;

  /// Base classes from the catalog: id, name, family name.
  List<({String id, String name, String family})> get classChoices => [
    for (final f in (classes?['families'] as List? ?? const []))
      for (final c in ((f as Map)['classes'] as List))
        (
          id: (c as Map)['id'] as String,
          name: c['name'] as String,
          family: f['name'] as String,
        ),
  ];

  String? get targetClassName {
    for (final c in classChoices) {
      if (c.id == targetClassId) return c.name;
    }
    return null;
  }
}

class ChapterInfo {
  const ChapterInfo({
    required this.n,
    required this.id,
    required this.available,
    required this.arrives,
    required this.status,
  });
  final int n;
  final String id;
  final bool available;
  final String? arrives;

  /// 'cleared', 'skipped' or null (open).
  final String? status;
  bool get cleared => status == 'cleared';
  bool get resolved => status != null;
}

/// Everything the core screens need, as last cached.
class ProjectionData {
  const ProjectionData({
    required this.ownerUserId,
    required this.displayName,
    required this.projectedAt,
    required this.syncedAt,
    required this.rules,
    required this.character,
    required this.skills,
    required this.catalog,
    required this.snapshots,
    required this.signals,
    required this.sources,
    required this.events,
    required this.ledger,
    this.habits = const [],
    this.habitChecks = const [],
    this.quests = const [],
    this.todos = const [],
    this.onboarding,
    this.trainingProgress = const {},
    this.cosmetics = const {},
    this.trialResults = const [],
    this.focusSessions = const [],
    this.classes = const [],
    this.unlocked = const {},
    this.achievementCatalog = const [],
    this.patchNotes = const [],
    this.innStays = const [],
  });

  final String ownerUserId;
  final String? displayName;
  final DateTime? projectedAt;
  final DateTime syncedAt;
  final Map<String, dynamic> rules;
  final CharacterState? character;
  final Map<String, SkillState> skills;
  final Map<String, SkillInfo> catalog;
  final List<AttrSnapshot> snapshots; // oldest first
  final List<SignalInfo> signals;
  final List<SourceInfo> sources;
  final List<EventRecord> events;
  final List<LedgerEntry> ledger;
  final List<HabitInfo> habits;
  final List<HabitCheckInfo> habitChecks;
  final List<QuestInfo> quests;
  final List<TodoInfo> todos;
  final OnboardingInfo? onboarding;

  /// chapter number -> 'cleared' | 'skipped'
  final Map<int, String> trainingProgress;

  /// unlocked cosmetic ids -> kind (title, frame, badge)
  final Map<String, String> cosmetics;

  /// Trial results the server accepted, newest first.
  final List<TrialResult> trialResults;

  /// Finished focus sessions, newest first.
  final List<FocusSessionInfo> focusSessions;

  /// State of every class (rank 0 = not earned yet), from the server.
  final List<ClassInfo> classes;

  /// Unlocked achievement id -> the day it was noticed.
  final Map<String, String> unlocked;
  final List<AchievementInfo> achievementCatalog;

  /// Weekly patch notes, newest week first.
  final List<PatchNoteInfo> patchNotes;

  /// Rest (Inn) stays, oldest first.
  final List<InnStay> innStays;

  int get unreadPatchNotes =>
      patchNotes.where((n) => n.openedAt == null).length;

  /// The latest accepted result of a Trial ('pushups' | 'plank' | 'cooper'), if any.
  TrialResult? latestTrial(String trial) {
    for (final t in trialResults) {
      if (t.trial == trial) return t;
    }
    return null;
  }

  /// Whole days until [trial] can be taken again; 0 when it can be taken now.
  int trialCooldownDays(String trial, DateTime now) {
    final last = latestTrial(trial);
    if (last == null) return 0;
    final days = rule(['trials', 'retake_cooldown_days'], 7).toInt();
    final ready = last.takenAt.add(Duration(days: days));
    if (!ready.isAfter(now)) return 0;
    return (ready.difference(now).inMinutes / 1440).ceil();
  }

  /// The six Training chapters from the rules, with this user's progress.
  List<ChapterInfo> get chapters => [
    for (final c in (rules['training']?['chapters'] as List? ?? const []))
      ChapterInfo(
        n: (c as Map)['n'] as int,
        id: c['id'] as String,
        available: c['available'] == true,
        arrives: c['arrives'] as String?,
        status: trainingProgress[c['n'] as int],
      ),
  ];

  List<QuestInfo> get firstQuests =>
      quests.where((q) => q.scope == 'first').toList();

  bool get isEmpty =>
      character == null || (skills.isEmpty && snapshots.isEmpty);

  int get totalSkillLevel => skills.values.fold(0, (a, s) => a + s.level);

  AttrSnapshot? latest(String attr) {
    for (var i = snapshots.length - 1; i >= 0; i--) {
      if (snapshots[i].attr == attr) return snapshots[i];
    }
    return null;
  }

  /// The reading `days` before the latest one (or the oldest we have, if the history is shorter).
  AttrSnapshot? earlier(String attr, int days) {
    final cur = latest(attr);
    if (cur == null) return null;
    final target = DateTime.parse(cur.date).subtract(Duration(days: days));
    AttrSnapshot? best;
    for (final s in snapshots.where((s) => s.attr == attr)) {
      if (!DateTime.parse(s.date).isAfter(target)) best = s;
    }
    return best ?? snapshots.firstWhere((s) => s.attr == attr);
  }

  /// Most recent day on which the shown value actually moved (for "last change explained").
  AttrSnapshot? lastMove(String attr) {
    final list = snapshots.where((s) => s.attr == attr).toList();
    for (var i = list.length - 1; i > 0; i--) {
      if ((list[i].shown - list[i - 1].shown).abs() > 1e-9) return list[i];
    }
    return null;
  }

  SkillInfo skillInfo(String id) => catalog[id] ?? SkillInfo(id, id, 'body');

  Map<String, double> weightsOf(String skillId) {
    final w =
        ((rules['skill_attribute_weights'] as Map?)?[skillId] as Map?) ??
        const {};
    return {
      for (final e in w.entries) e.key as String: (e.value as num).toDouble(),
    };
  }

  EventRecord? event(String id) {
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  num rule(List<String> path, num fallback) {
    dynamic cur = rules;
    for (final k in path) {
      if (cur is Map && cur.containsKey(k)) {
        cur = cur[k];
      } else {
        return fallback;
      }
    }
    return cur is num ? cur : fallback;
  }
}

class InnStay {
  const InnStay({required this.id, required this.start, required this.end});
  final String id;

  /// YYYY-MM-DD, inclusive.
  final String start;
  final String end;

  int get days =>
      DateTime.parse(end).difference(DateTime.parse(start)).inDays + 1;
  bool covers(String day) =>
      start.compareTo(day) <= 0 && day.compareTo(end) <= 0;
}

class ClassEventInfo {
  const ClassEventInfo(this.date, this.event, this.rank);
  final String date;

  /// earned | rank_up | dormant | reactivated
  final String event;
  final int rank;
}

class ClassInfo {
  const ClassInfo({
    required this.classId,
    required this.family,
    required this.kind,
    required this.rank,
    required this.dormant,
    required this.dormantSince,
    required this.heldSince,
    required this.rankSince,
    required this.history,
  });
  final String classId;
  final String family;

  /// ranked | hybrid | rare
  final String kind;

  /// 0 = not earned; 1.. = position in the rules' rank list.
  final int rank;
  final bool dormant;
  final String? dormantSince;
  final String? heldSince;
  final String? rankSince;
  final List<ClassEventInfo> history;

  bool get earned => rank > 0;
  bool get awake => earned && !dormant;
}

class AchievementInfo {
  const AchievementInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.kind,
    required this.hidden,
    required this.available,
  });
  final String id;
  final String name;
  final String description;
  final String kind;
  final bool hidden;
  final bool available;
}

/// One weekly patch note: the server's JSON, read through typed getters.
class PatchNoteInfo {
  const PatchNoteInfo({
    required this.weekStart,
    required this.json,
    required this.openedAt,
  });
  final String weekStart;
  final Map<String, dynamic> json;
  final DateTime? openedAt;

  String get weekEnd => '${json['week_end'] ?? weekStart}';
  bool get quiet => json['quiet'] == true;
  List<Map<String, dynamic>> list(String key) =>
      ((json[key] as List?) ?? const []).cast<Map<String, dynamic>>();
  List<String> strings(String key) =>
      ((json[key] as List?) ?? const []).cast<String>();
}

class TrialResult {
  const TrialResult({
    required this.id,
    required this.trial,
    required this.value,
    required this.durationS,
    required this.vo2max,
    required this.percentile,
    required this.takenAt,
  });
  final String id;

  /// 'pushups' | 'plank' | 'cooper'
  final String trial;

  /// Reps, seconds or metres.
  final double value;
  final int durationS;
  final double? vo2max;
  final double percentile;
  final DateTime takenAt;
}

class FocusSessionInfo {
  const FocusSessionInfo({
    required this.id,
    required this.tag,
    required this.skillId,
    required this.actualMin,
    required this.startedAt,
    required this.endedAt,
    required this.verified,
    required this.unverifiedReason,
  });
  final String id;
  final String tag;
  final String skillId;
  final double actualMin;
  final DateTime startedAt;
  final DateTime endedAt;
  final bool verified;
  final String? unverifiedReason;
}

Map<String, dynamic> decodeMap(String s) =>
    (jsonDecode(s) as Map).cast<String, dynamic>();

/// Total XP needed to reach [level] on the rules' skill curve: a * (L-1)^p. Only used to label
/// milestones ("XP to go"); level bars use the server-provided floor/next values. Tested against
/// the engine's golden fixture.
double skillXpForLevel(ProjectionData d, int level) {
  final a = d.rule(['curves', 'skill', 'a'], 0.898).toDouble();
  final p = d.rule(['curves', 'skill', 'p'], 2.2965).toDouble();
  return a * math.pow(level - 1, p);
}
