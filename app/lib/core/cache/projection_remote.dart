import 'package:supabase_flutter/supabase_flutter.dart';

/// Rows as the server returned them. Kept as plain maps so the cache layer is testable without a backend.
class RemoteProjection {
  const RemoteProjection({
    required this.userId,
    required this.displayName,
    required this.projectedAt,
    required this.rulesVersion,
    required this.rules,
    required this.character,
    required this.catalog,
    required this.userSkills,
    required this.snapshots,
    required this.signals,
    required this.sources,
    required this.events,
    required this.ledger,
    this.habits = const [],
    this.habitChecks = const [],
    this.quests = const [],
    this.todos = const [],
    this.profile,
    this.state,
    this.trainingProgress = const [],
    this.cosmetics = const [],
    this.classes,
    this.trialResults = const [],
    this.focusSessions = const [],
    this.userClasses = const [],
    this.achievements = const [],
    this.patchNotes = const [],
    this.achievementCatalog,
    this.innStays = const [],
  });

  final String userId;
  final String? displayName;
  final String? projectedAt;
  final int? rulesVersion;
  final Map<String, dynamic>? rules;
  final Map<String, dynamic>? character;
  final List<Map<String, dynamic>> catalog;
  final List<Map<String, dynamic>> userSkills;
  final List<Map<String, dynamic>> snapshots;
  final List<Map<String, dynamic>> signals;
  final List<Map<String, dynamic>> sources;
  final List<Map<String, dynamic>> events;
  final List<Map<String, dynamic>> ledger;
  final List<Map<String, dynamic>> habits;
  final List<Map<String, dynamic>> habitChecks;
  final List<Map<String, dynamic>> quests;
  final List<Map<String, dynamic>> todos;
  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? state;
  final List<Map<String, dynamic>> trainingProgress;
  final List<Map<String, dynamic>> cosmetics;
  final Map<String, dynamic>? classes;
  final List<Map<String, dynamic>> trialResults;
  final List<Map<String, dynamic>> focusSessions;
  final List<Map<String, dynamic>> userClasses;
  final List<Map<String, dynamic>> achievements;
  final List<Map<String, dynamic>> patchNotes;
  final Map<String, dynamic>? achievementCatalog;
  final List<Map<String, dynamic>> innStays;
}

abstract class ProjectionRemote {
  /// Throws on any failure (offline, 401, ...); the caller keeps the old cache.
  Future<RemoteProjection> fetch();
}

/// How much history the app keeps for the log and the "last 14 days" / "this month" views.
const cacheEventDays = 90;
const cacheSnapshotDays = 35;

class SupabaseProjectionRemote implements ProjectionRemote {
  SupabaseProjectionRemote(this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final SupabaseClient _client;
  final DateTime Function() _now;

  static const _page = 1000;

  Future<List<Map<String, dynamic>>> _all(
    PostgrestTransformBuilder<List<Map<String, dynamic>>> Function(
      int from,
      int to,
    )
    page,
  ) async {
    final out = <Map<String, dynamic>>[];
    for (var from = 0; ; from += _page) {
      final rows = await page(from, from + _page - 1);
      out.addAll(rows);
      if (rows.length < _page) return out;
    }
  }

  String _day(int daysAgo) => _now()
      .toUtc()
      .subtract(Duration(days: daysAgo))
      .toIso8601String()
      .substring(0, 10);

  @override
  Future<RemoteProjection> fetch() async {
    final uid = _client.auth.currentUser!.id;
    final state = await _client
        .from('projection_state')
        .select(
          'rules_version, projected_at, prologue_completed_at, training_started_at, training_before, training_finished_at, training_dismissed_at',
        )
        .eq('user_id', uid)
        .maybeSingle();
    final version = state?['rules_version'] as int?;

    // Named, so a result can never be read from the wrong position.
    final q = <String, Future<Object?>>{
      'profile': _client
          .from('profiles')
          .select(
            'display_name, avatar, focus_goals, target_class_id, main_class_id, displayed_title',
          )
          .eq('id', uid)
          .maybeSingle(),
      'rules': version == null
          ? Future<Object?>.value(null)
          : _client
                .from('rules')
                .select('json')
                .eq('version', version)
                .maybeSingle(),
      'character': _client
          .from('character')
          .select()
          .eq('user_id', uid)
          .maybeSingle(),
      'catalog': _client.from('skills').select('id, name, family'),
      'userSkills': _client.from('user_skills').select().eq('user_id', uid),
      'snapshots': _all(
        (a, b) => _client
            .from('attribute_snapshots')
            .select()
            .eq('user_id', uid)
            .gte('date', _day(cacheSnapshotDays))
            .order('date')
            .order('attr')
            .range(a, b),
      ),
      'signals': _client
          .from('capability_signals')
          .select('id, attr, kind, value, percentile, measured_at')
          .eq('user_id', uid)
          .order('measured_at'),
      'sources': _client
          .from('sources')
          .select('id, kind, status, last_sync_at')
          .eq('user_id', uid),
      'events': _all(
        (a, b) => _client
            .from('events')
            .select(
              'id, kind, activity, start_at, end_at, quantity, tier, hold_reason, proof_ref, sources(kind), event_links!event_links_event_id_fkey(merged_into_event_id)',
            )
            .eq('user_id', uid)
            .neq('kind', 'metric')
            .gte('end_at', '${_day(cacheEventDays)}T00:00:00Z')
            .order('start_at')
            .order('id')
            .range(a, b),
      ),
      'ledger': _all(
        (a, b) => _client
            .from('xp_ledger')
            .select('event_id, skill_id, day, eff_xp, awarded_xp, ghost_xp')
            .eq('user_id', uid)
            .gte('day', _day(cacheEventDays))
            .order('day')
            .order('id')
            .range(a, b),
      ),
      'habits': _client
          .from('habits')
          .select('id, name, verified, rule, weekdays, created_on, archived_at')
          .eq('user_id', uid)
          .order('created_on'),
      'habitChecks': _all(
        (a, b) => _client
            .from('habit_checks')
            .select('habit_id, date, passed, source')
            .eq('user_id', uid)
            .gte('date', _day(cacheEventDays))
            .order('date')
            .order('habit_id')
            .range(a, b),
      ),
      'quests': _client
          .from('quests')
          .select()
          .eq('user_id', uid)
          .or('scope.eq.first,period_end.gte.${_day(cacheSnapshotDays)}')
          .order('period_start')
          .order('slot'),
      'todos': _client
          .from('todos')
          .select(
            'id, title, category, size, kind, skill_id, link_rule, due_on, done_at, created_at',
          )
          .eq('user_id', uid)
          .order('created_at'),
      'trainingProgress': _client
          .from('training_progress')
          .select('chapter, status')
          .eq('user_id', uid),
      'cosmetics': _client
          .from('user_cosmetics')
          .select('id, kind')
          .eq('user_id', uid),
      'classes': _client
          .from('catalogs')
          .select('json')
          .eq('name', 'classes')
          .maybeSingle(),
      'trialResults': _client
          .from('trial_results')
          .select('id, trial, value, duration_s, vo2max, percentile, taken_at')
          .eq('user_id', uid)
          .order('taken_at', ascending: false)
          .limit(60),
      'userClasses': _client
          .from('user_classes')
          .select(
            'class_id, family, kind, rank, dormant, dormant_since, held_since, rank_since, history',
          )
          .eq('user_id', uid),
      'achievements': _client
          .from('user_achievements')
          .select('achievement_id, unlocked_on')
          .eq('user_id', uid),
      'patchNotes': _client
          .from('patch_notes')
          .select('week_start, json, opened_at')
          .eq('user_id', uid)
          .order('week_start', ascending: false)
          .limit(26),
      'innStays': _client
          .from('inn_stays')
          .select('id, start_date, end_date')
          .eq('user_id', uid)
          .order('start_date'),
      'achievementCatalog': _client
          .from('catalogs')
          .select('json')
          .eq('name', 'achievements')
          .maybeSingle(),
      'focusSessions': _client
          .from('focus_sessions')
          .select(
            'id, tag, skill_id, actual_min, started_at, ended_at, verified, unverified_reason',
          )
          .eq('user_id', uid)
          .gte('started_at', '${_day(cacheEventDays)}T00:00:00Z')
          .order('started_at', ascending: false)
          .limit(200),
    };
    final res = Map.fromIterables(q.keys, await Future.wait(q.values));
    List<Map<String, dynamic>> rows(String k) =>
        (res[k] as List).cast<Map<String, dynamic>>();

    final profile = res['profile'] as Map<String, dynamic>?;
    final rules = res['rules'] as Map<String, dynamic>?;
    return RemoteProjection(
      userId: uid,
      displayName: profile?['display_name'] as String?,
      projectedAt: state?['projected_at'] as String?,
      rulesVersion: version,
      rules: (rules?['json'] as Map?)?.cast<String, dynamic>(),
      character: res['character'] as Map<String, dynamic>?,
      catalog: rows('catalog'),
      userSkills: rows('userSkills'),
      snapshots: rows('snapshots'),
      signals: rows('signals'),
      sources: rows('sources'),
      events: rows('events'),
      ledger: rows('ledger'),
      profile: profile,
      state: state,
      trainingProgress: rows('trainingProgress'),
      cosmetics: rows('cosmetics'),
      classes: ((res['classes'] as Map?)?['json'] as Map?)
          ?.cast<String, dynamic>(),
      habits: rows('habits'),
      habitChecks: rows('habitChecks'),
      quests: rows('quests'),
      todos: rows('todos'),
      trialResults: rows('trialResults'),
      focusSessions: rows('focusSessions'),
      userClasses: rows('userClasses'),
      innStays: rows('innStays'),
      achievements: rows('achievements'),
      patchNotes: rows('patchNotes'),
      achievementCatalog: ((res['achievementCatalog'] as Map?)?['json'] as Map?)
          ?.cast<String, dynamic>(),
    );
  }
}
