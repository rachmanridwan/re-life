import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/cache/projection_remote.dart';
import 'package:relife/core/cache/projection_repository.dart';
import 'package:relife/core/db/app_database.dart';

/// Rows produced by the real engine (tool/gen_app_fixture.mjs), in the shape the app reads.
Map<String, dynamic> sampleJson() =>
    jsonDecode(File('test/fixtures/projection_sample.json').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> _rows(Object? v) =>
    (v as List).cast<Map<String, dynamic>>();

RemoteProjection sampleRemote({
  String userId = 'u-sample',
  void Function(Map<String, dynamic>)? tweak,
}) {
  final j = sampleJson();
  tweak?.call(j);
  return RemoteProjection(
    userId: userId,
    displayName: j['display_name'] as String?,
    projectedAt: j['projected_at'] as String?,
    rulesVersion: j['rules_version'] as int?,
    rules: (j['rules'] as Map?)?.cast<String, dynamic>(),
    character: (j['character'] as Map?)?.cast<String, dynamic>(),
    catalog: _rows(j['catalog']),
    userSkills: _rows(j['user_skills']),
    snapshots: _rows(j['attribute_snapshots']),
    signals: _rows(j['capability_signals']),
    sources: _rows(j['sources']),
    events: _rows(j['events']),
    ledger: _rows(j['xp_ledger']),
    habits: _rows(j['habits'] ?? []),
    habitChecks: _rows(j['habit_checks'] ?? []),
    quests: _rows(j['quests'] ?? []),
    todos: _rows(j['todos'] ?? []),
    profile: (j['profile'] as Map?)?.cast<String, dynamic>(),
    state: (j['state'] as Map?)?.cast<String, dynamic>(),
    trainingProgress: _rows(j['training_progress'] ?? []),
    cosmetics: _rows(j['cosmetics'] ?? []),
    classes: (j['classes'] as Map?)?.cast<String, dynamic>(),
    trialResults: _rows(j['trial_results'] ?? []),
    focusSessions: _rows(j['focus_sessions'] ?? []),
    userClasses: _rows(j['user_classes'] ?? []),
    innStays: _rows(j['inn_stays'] ?? []),
    achievements: _rows(j['user_achievements'] ?? []),
    patchNotes: _rows(j['patch_notes'] ?? []),
    achievementCatalog: (j['achievement_catalog'] as Map?)
        ?.cast<String, dynamic>(),
  );
}

class FakeProjectionRemote implements ProjectionRemote {
  FakeProjectionRemote([RemoteProjection Function()? build])
    : _build = build ?? sampleRemote;
  RemoteProjection Function() _build;
  Object? failWith;
  int fetches = 0;

  void serve(RemoteProjection Function() build) => _build = build;

  @override
  Future<RemoteProjection> fetch() async {
    fetches++;
    if (failWith != null) throw failWith!;
    return _build();
  }
}

/// A repository over an in-memory database, with a fixed clock.
({AppDatabase db, ProjectionRepository repo, FakeProjectionRemote remote})
newRepo({DateTime? now, FakeProjectionRemote? remote}) {
  final db = AppDatabase(NativeDatabase.memory());
  final r = remote ?? FakeProjectionRemote();
  return (
    db: db,
    repo: ProjectionRepository(
      db: db,
      remote: r,
      now: () => now ?? DateTime.utc(2026, 11, 26, 9, 5),
    ),
    remote: r,
  );
}

/// Convenience for tests that need parsed data without going through the UI.
Future<ProjectionData> loadSample() async {
  final t = newRepo();
  return t.repo.refresh();
}
