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
        .select('rules_version, projected_at')
        .eq('user_id', uid)
        .maybeSingle();
    final version = state?['rules_version'] as int?;

    final results = await Future.wait<Object?>([
      _client
          .from('profiles')
          .select('display_name')
          .eq('id', uid)
          .maybeSingle(),
      version == null
          ? Future<Object?>.value(null)
          : _client
                .from('rules')
                .select('json')
                .eq('version', version)
                .maybeSingle(),
      _client.from('character').select().eq('user_id', uid).maybeSingle(),
      _client.from('skills').select('id, name, family'),
      _client.from('user_skills').select().eq('user_id', uid),
      _all(
        (a, b) => _client
            .from('attribute_snapshots')
            .select()
            .eq('user_id', uid)
            .gte('date', _day(cacheSnapshotDays))
            .order('date')
            .order('attr')
            .range(a, b),
      ),
      _client
          .from('capability_signals')
          .select('id, attr, kind, value, percentile, measured_at')
          .eq('user_id', uid)
          .order('measured_at'),
      _client
          .from('sources')
          .select('id, kind, status, last_sync_at')
          .eq('user_id', uid),
      _all(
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
      _all(
        (a, b) => _client
            .from('xp_ledger')
            .select('event_id, skill_id, day, eff_xp, awarded_xp, ghost_xp')
            .eq('user_id', uid)
            .gte('day', _day(cacheEventDays))
            .order('day')
            .order('id')
            .range(a, b),
      ),
    ]);

    final profile = results[0] as Map<String, dynamic>?;
    final rules = results[1] as Map<String, dynamic>?;
    return RemoteProjection(
      userId: uid,
      displayName: profile?['display_name'] as String?,
      projectedAt: state?['projected_at'] as String?,
      rulesVersion: version,
      rules: (rules?['json'] as Map?)?.cast<String, dynamic>(),
      character: results[2] as Map<String, dynamic>?,
      catalog: (results[3] as List).cast<Map<String, dynamic>>(),
      userSkills: (results[4] as List).cast<Map<String, dynamic>>(),
      snapshots: results[5] as List<Map<String, dynamic>>,
      signals: (results[6] as List).cast<Map<String, dynamic>>(),
      sources: (results[7] as List).cast<Map<String, dynamic>>(),
      events: results[8] as List<Map<String, dynamic>>,
      ledger: results[16] as List<Map<String, dynamic>>,
      profile: profile,
      state: state,
      trainingProgress: (results[13] as List).cast<Map<String, dynamic>>(),
      cosmetics: (results[14] as List).cast<Map<String, dynamic>>(),
      classes: ((results[15] as Map?)?['json'] as Map?)
          ?.cast<String, dynamic>(),
      habits: results[9] as List<Map<String, dynamic>>,
      habitChecks: results[10] as List<Map<String, dynamic>>,
      quests: results[11] as List<Map<String, dynamic>>,
      todos: results[12] as List<Map<String, dynamic>>,
    );
  }
}
