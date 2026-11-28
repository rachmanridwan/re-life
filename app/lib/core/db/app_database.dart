import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Small key/value store for local-only metadata (e.g. the Apple Health sync cursor, namespaced by
/// user id). Wiped on sign-out together with the projection cache.
class LocalMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

// ---------------------------------------------------------------- projection cache (M3)
// A copy of what the server computed, so the status window paints from disk in well under a
// second and keeps working offline. Replaced as ONE transaction per refresh, so a screen never
// mixes two projections. Contains health-derived data: wiped on sign-out.

/// Single row (id = 1): who the cache belongs to and which projection it holds.
class CacheState extends Table {
  IntColumn get id => integer()();
  TextColumn get ownerUserId => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get projectedAt => text().nullable()();
  TextColumn get syncedAt => text()();
  IntColumn get rulesVersion => integer().nullable()();

  /// The rules JSON at `rulesVersion` (never "latest"), so weights always match the numbers.
  TextColumn get rulesJson => text().nullable()();

  /// Highest character level the user has seen celebrated; null until the first sync, so the very
  /// first import never pops a level-up.
  IntColumn get acknowledgedLevel => integer().nullable()();
  TextColumn get pendingLevelUpJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedCharacter extends Table {
  IntColumn get id => integer()();
  RealColumn get totalXp => real()();
  IntColumn get level => integer()();
  RealColumn get levelFloorXp => real()();
  RealColumn get nextLevelXp => real().nullable()();
  RealColumn get restedPool => real()();
  RealColumn get taskXpToday => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedSkillCatalog extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get family => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedUserSkills extends Table {
  TextColumn get skillId => text()();
  RealColumn get totalXp => real()();
  RealColumn get verifiedXp => real()();
  RealColumn get ghostXp => real()();
  IntColumn get level => integer()();
  RealColumn get levelFloorXp => real()();
  RealColumn get nextLevelXp => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {skillId};
}

class CachedSnapshots extends Table {
  TextColumn get date => text()();
  TextColumn get attr => text()();
  RealColumn get effort => real().nullable()();
  RealColumn get capability => real().nullable()();
  RealColumn get raw => real()();
  RealColumn get shown => real()();
  RealColumn get peak => real()();
  RealColumn get floor => real().nullable()();
  TextColumn get reasonJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {date, attr};
}

class CachedSignals extends Table {
  TextColumn get id => text()();
  TextColumn get attr => text()();
  TextColumn get kind => text()();
  RealColumn get value => real()();
  RealColumn get percentile => real()();
  TextColumn get measuredAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedSources extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get status => text()();
  TextColumn get lastSyncAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedEvents extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get activity => text().nullable()();
  TextColumn get startAt => text()();
  TextColumn get endAt => text()();
  TextColumn get quantityJson => text()();
  TextColumn get tier => text()();
  TextColumn get holdReason => text().nullable()();
  BoolColumn get merged => boolean()();
  TextColumn get proofRef => text().nullable()();
  TextColumn get sourceKind => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedLedger extends Table {
  IntColumn get rowId => integer().autoIncrement()();
  TextColumn get eventId => text().nullable()();
  TextColumn get skillId => text()();
  TextColumn get day => text()();
  RealColumn get effXp => real()();
  RealColumn get awardedXp => real()();
  RealColumn get ghostXp => real()();
}

class CachedHabits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get verified => boolean()();
  TextColumn get ruleJson => text().nullable()();
  TextColumn get weekdaysJson => text()();
  TextColumn get createdOn => text()();
  BoolColumn get archived => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedHabitChecks extends Table {
  TextColumn get habitId => text()();
  TextColumn get date => text()();
  BoolColumn get passed => boolean()();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {habitId, date};
}

class CachedQuests extends Table {
  TextColumn get id => text()();
  TextColumn get scope => text()();
  TextColumn get periodStart => text()();
  TextColumn get periodEnd => text()();
  IntColumn get slot => integer()();
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get paramsJson => text()();
  RealColumn get target => real()();
  RealColumn get progress => real()();
  TextColumn get status => text()();
  TextColumn get completedOn => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedTodos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get size => text()();
  TextColumn get kind => text()();
  TextColumn get skillId => text().nullable()();
  TextColumn get linkRuleJson => text().nullable()();
  TextColumn get dueOn => text().nullable()();
  TextColumn get doneAt => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Profile, Prologue and Training state (one row), so the onboarding gate works offline.
class CachedOnboarding extends Table {
  IntColumn get id => integer()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarJson => text()();
  TextColumn get focusGoalsJson => text()();
  TextColumn get targetClassId => text().nullable()();
  TextColumn get prologueCompletedAt => text().nullable()();
  TextColumn get trainingStartedAt => text().nullable()();
  TextColumn get trainingBeforeJson => text().nullable()();
  TextColumn get trainingFinishedAt => text().nullable()();
  TextColumn get trainingDismissedAt => text().nullable()();
  TextColumn get classesJson => text().nullable()();
  TextColumn get mainClassId => text().nullable()();
  TextColumn get displayedTitle => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedTrainingProgress extends Table {
  IntColumn get chapter => integer()();
  TextColumn get status => text()();

  @override
  Set<Column<Object>> get primaryKey => {chapter};
}

class CachedCosmetics extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Class state per class (rank, dormant): derived on the server, read-only here.
class CachedUserClasses extends Table {
  TextColumn get classId => text()();
  TextColumn get family => text()();
  TextColumn get kind => text()();
  IntColumn get rank => integer()();
  BoolColumn get dormant => boolean()();
  TextColumn get dormantSince => text().nullable()();
  TextColumn get heldSince => text().nullable()();
  TextColumn get rankSince => text().nullable()();
  TextColumn get historyJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {classId};
}

class CachedAchievements extends Table {
  TextColumn get id => text()();
  TextColumn get unlockedOn => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedPatchNotes extends Table {
  TextColumn get weekStart => text()();
  TextColumn get json => text()();
  TextColumn get openedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {weekStart};
}

/// Inn (rest) stays, read-only here; changes go through the Inn service so the server checks the limits.
class CachedInnStays extends Table {
  TextColumn get id => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Static catalogs the screens need offline (the achievements list).
class CachedCatalogs extends Table {
  TextColumn get name => text()();
  TextColumn get json => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// Trial results (push-ups, plank, Cooper run) as the server stored them: only runs it verified exist.
class CachedTrialResults extends Table {
  TextColumn get id => text()();
  TextColumn get trial => text()();
  RealColumn get value => real()();
  IntColumn get durationS => integer()();
  RealColumn get vo2max => real().nullable()();
  RealColumn get percentile => real()();
  TextColumn get takenAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Finished focus sessions, verified or not.
class CachedFocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get tag => text()();
  TextColumn get skillId => text()();
  RealColumn get actualMin => real()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text()();
  BoolColumn get verified => boolean()();
  TextColumn get unverifiedReason => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    LocalMeta,
    CacheState,
    CachedCharacter,
    CachedSkillCatalog,
    CachedUserSkills,
    CachedSnapshots,
    CachedSignals,
    CachedSources,
    CachedEvents,
    CachedLedger,
    CachedHabits,
    CachedHabitChecks,
    CachedQuests,
    CachedTodos,
    CachedOnboarding,
    CachedTrainingProgress,
    CachedCosmetics,
    CachedTrialResults,
    CachedFocusSessions,
    CachedUserClasses,
    CachedAchievements,
    CachedPatchNotes,
    CachedCatalogs,
    CachedInnStays,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the app database in the app's documents directory.
  /// Treasury uses its own encrypted file (M8), never this one.
  factory AppDatabase.open() => AppDatabase(
    LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(
        File(p.join(dir.path, 'relife.sqlite')),
      );
    }),
  );

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          cacheState,
          cachedCharacter,
          cachedSkillCatalog,
          cachedUserSkills,
          cachedSnapshots,
          cachedSignals,
          cachedSources,
          cachedEvents,
          cachedLedger,
        ]) {
          await m.createTable(t);
        }
      }
      if (from < 3) {
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          cachedHabits,
          cachedHabitChecks,
          cachedQuests,
          cachedTodos,
        ]) {
          await m.createTable(t);
        }
      }
      if (from < 4) {
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          cachedOnboarding,
          cachedTrainingProgress,
          cachedCosmetics,
        ]) {
          await m.createTable(t);
        }
      }
      if (from < 5) {
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          cachedTrialResults,
          cachedFocusSessions,
        ]) {
          await m.createTable(t);
        }
      }
      if (from < 6) {
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          cachedUserClasses,
          cachedAchievements,
          cachedPatchNotes,
          cachedCatalogs,
        ]) {
          await m.createTable(t);
        }
        await m.addColumn(cachedOnboarding, cachedOnboarding.mainClassId);
        await m.addColumn(cachedOnboarding, cachedOnboarding.displayedTitle);
      }
      if (from < 7) await m.createTable(cachedInnStays);
    },
  );

  Future<String?> getMeta(String key) async => (await (select(
    localMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> deleteMeta(String key) =>
      (delete(localMeta)..where((t) => t.key.equals(key))).go();

  Future<void> setMeta(String key, String value) => into(
    localMeta,
  ).insertOnConflictUpdate(LocalMetaData(key: key, value: value));

  /// Removes everything derived from or tied to a user: the projection cache and the sync cursor.
  /// Called on sign-out and whenever the signed-in user differs from the cache owner.
  Future<void> wipeUserData() => transaction(() async {
    for (final t in allTables) {
      await customStatement('DELETE FROM ${t.actualTableName}');
    }
  });
}
