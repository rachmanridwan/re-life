import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'level_up.dart';
import 'projection_models.dart';
import 'projection_remote.dart';

/// Reads and writes the on-device copy of the server projection.
///
/// - [read] only touches the local database: the first paint never waits for the network.
/// - [refresh] fetches everything, then replaces the cache in ONE transaction, stamped with the
///   server's `projected_at`, so a screen never shows a mix of two projections.
/// - If the signed-in user is not the cache owner, the old cache is wiped first.
class ProjectionRepository {
  ProjectionRepository({
    required AppDatabase db,
    required ProjectionRemote remote,
    DateTime Function()? now,
  }) : _db = db,
       _remote = remote,
       _now = now ?? DateTime.now;

  final AppDatabase _db;
  final ProjectionRemote _remote;
  final DateTime Function() _now;

  Future<CacheStateData?> _state() => (_db.select(
    _db.cacheState,
  )..where((t) => t.id.equals(1))).getSingleOrNull();

  /// Last cached projection, or null if nothing was ever synced (for [userId], when given).
  Future<ProjectionData?> read({String? userId}) async {
    final state = await _state();
    if (state == null || (userId != null && state.ownerUserId != userId)) {
      return null;
    }

    final character = await _db.select(_db.cachedCharacter).getSingleOrNull();
    final skills = await _db.select(_db.cachedUserSkills).get();
    final catalog = await _db.select(_db.cachedSkillCatalog).get();
    final snaps =
        await (_db.select(_db.cachedSnapshots)..orderBy([
              (t) => OrderingTerm.asc(t.date),
              (t) => OrderingTerm.asc(t.attr),
            ]))
            .get();
    final signals = await (_db.select(
      _db.cachedSignals,
    )..orderBy([(t) => OrderingTerm.asc(t.measuredAt)])).get();
    final sources = await _db.select(_db.cachedSources).get();
    final events = await (_db.select(
      _db.cachedEvents,
    )..orderBy([(t) => OrderingTerm.asc(t.startAt)])).get();
    final ledger = await _db.select(_db.cachedLedger).get();
    final habits = await _db.select(_db.cachedHabits).get();
    final habitChecks = await _db.select(_db.cachedHabitChecks).get();
    final quests =
        await (_db.select(_db.cachedQuests)..orderBy([
              (t) => OrderingTerm.asc(t.periodStart),
              (t) => OrderingTerm.asc(t.slot),
            ]))
            .get();
    final todos = await (_db.select(
      _db.cachedTodos,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();

    final ob = await _db.select(_db.cachedOnboarding).getSingleOrNull();
    final progress = await _db.select(_db.cachedTrainingProgress).get();
    final cosmetics = await _db.select(_db.cachedCosmetics).get();
    final trials = await (_db.select(
      _db.cachedTrialResults,
    )..orderBy([(t) => OrderingTerm.desc(t.takenAt)])).get();
    final focus = await (_db.select(
      _db.cachedFocusSessions,
    )..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();
    final userClasses = await _db.select(_db.cachedUserClasses).get();
    final inn = await (_db.select(
      _db.cachedInnStays,
    )..orderBy([(t) => OrderingTerm.asc(t.startDate)])).get();
    final achievements = await _db.select(_db.cachedAchievements).get();
    final notes = await (_db.select(
      _db.cachedPatchNotes,
    )..orderBy([(t) => OrderingTerm.desc(t.weekStart)])).get();
    final catalogRow = await (_db.select(
      _db.cachedCatalogs,
    )..where((t) => t.name.equals('achievements'))).getSingleOrNull();

    return ProjectionData(
      ownerUserId: state.ownerUserId,
      displayName: state.displayName,
      projectedAt: state.projectedAt == null
          ? null
          : DateTime.parse(state.projectedAt!),
      syncedAt: DateTime.parse(state.syncedAt),
      rules: state.rulesJson == null ? const {} : decodeMap(state.rulesJson!),
      character: character == null
          ? null
          : CharacterState(
              totalXp: character.totalXp,
              level: character.level,
              floorXp: character.levelFloorXp,
              nextXp: character.nextLevelXp,
              restedPool: character.restedPool,
              taskXpToday: character.taskXpToday,
            ),
      skills: {
        for (final s in skills)
          s.skillId: SkillState(
            skillId: s.skillId,
            totalXp: s.totalXp,
            verifiedXp: s.verifiedXp,
            ghostXp: s.ghostXp,
            level: s.level,
            floorXp: s.levelFloorXp,
            nextXp: s.nextLevelXp,
          ),
      },
      catalog: {
        for (final c in catalog) c.id: SkillInfo(c.id, c.name, c.family),
      },
      snapshots: [
        for (final s in snaps)
          AttrSnapshot(
            date: s.date,
            attr: s.attr,
            effort: s.effort,
            capability: s.capability,
            raw: s.raw,
            shown: s.shown,
            peak: s.peak,
            floor: s.floor,
            reason: decodeMap(s.reasonJson),
          ),
      ],
      signals: [
        for (final s in signals)
          SignalInfo(
            id: s.id,
            attr: s.attr,
            kind: s.kind,
            value: s.value,
            percentile: s.percentile,
            measuredAt: DateTime.parse(s.measuredAt),
          ),
      ],
      sources: [
        for (final s in sources)
          SourceInfo(
            id: s.id,
            kind: s.kind,
            status: s.status,
            lastSyncAt: s.lastSyncAt == null
                ? null
                : DateTime.parse(s.lastSyncAt!),
          ),
      ],
      events: [
        for (final e in events)
          EventRecord(
            id: e.id,
            kind: e.kind,
            activity: e.activity,
            start: DateTime.parse(e.startAt),
            end: DateTime.parse(e.endAt),
            quantity: decodeMap(e.quantityJson),
            tier: e.tier,
            holdReason: e.holdReason,
            merged: e.merged,
            proofRef: e.proofRef,
            sourceKind: e.sourceKind,
          ),
      ],
      onboarding: ob == null
          ? null
          : OnboardingInfo(
              displayName: ob.displayName,
              avatar: decodeMap(ob.avatarJson),
              focusGoals: [
                for (final g in (jsonDecode(ob.focusGoalsJson) as List))
                  g as String,
              ],
              targetClassId: ob.targetClassId,
              prologueCompletedAt: ob.prologueCompletedAt == null
                  ? null
                  : DateTime.parse(ob.prologueCompletedAt!),
              trainingStartedAt: ob.trainingStartedAt == null
                  ? null
                  : DateTime.parse(ob.trainingStartedAt!),
              trainingBefore: ob.trainingBeforeJson == null
                  ? const {}
                  : {
                      for (final e in decodeMap(ob.trainingBeforeJson!).entries)
                        e.key: (e.value as num).toDouble(),
                    },
              trainingFinishedAt: ob.trainingFinishedAt == null
                  ? null
                  : DateTime.parse(ob.trainingFinishedAt!),
              trainingDismissedAt: ob.trainingDismissedAt == null
                  ? null
                  : DateTime.parse(ob.trainingDismissedAt!),
              classes: ob.classesJson == null
                  ? null
                  : decodeMap(ob.classesJson!),
              mainClassId: ob.mainClassId,
              displayedTitle: ob.displayedTitle,
            ),
      trainingProgress: {for (final p in progress) p.chapter: p.status},
      cosmetics: {for (final c in cosmetics) c.id: c.kind},
      trialResults: [
        for (final t in trials)
          TrialResult(
            id: t.id,
            trial: t.trial,
            value: t.value,
            durationS: t.durationS,
            vo2max: t.vo2max,
            percentile: t.percentile,
            takenAt: DateTime.parse(t.takenAt),
          ),
      ],
      classes: [
        for (final c in userClasses)
          ClassInfo(
            classId: c.classId,
            family: c.family,
            kind: c.kind,
            rank: c.rank,
            dormant: c.dormant,
            dormantSince: c.dormantSince,
            heldSince: c.heldSince,
            rankSince: c.rankSince,
            history: [
              for (final h in (jsonDecode(c.historyJson) as List))
                ClassEventInfo(
                  (h as Map)['date'] as String,
                  h['event'] as String,
                  (h['rank'] as num).toInt(),
                ),
            ],
          ),
      ],
      innStays: [
        for (final i in inn)
          InnStay(id: i.id, start: i.startDate, end: i.endDate),
      ],
      unlocked: {for (final a in achievements) a.id: a.unlockedOn},
      achievementCatalog: catalogRow == null
          ? const []
          : [
              for (final a
                  in (decodeMap(catalogRow.json)['achievements'] as List))
                AchievementInfo(
                  id: (a as Map)['id'] as String,
                  name: a['name'] as String,
                  description: a['description'] as String,
                  kind: a['kind'] as String,
                  hidden: a['hidden'] == true,
                  available: a['available'] != false,
                ),
            ],
      patchNotes: [
        for (final n in notes)
          PatchNoteInfo(
            weekStart: n.weekStart,
            json: decodeMap(n.json),
            openedAt: n.openedAt == null ? null : DateTime.parse(n.openedAt!),
          ),
      ],
      focusSessions: [
        for (final f in focus)
          FocusSessionInfo(
            id: f.id,
            tag: f.tag,
            skillId: f.skillId,
            actualMin: f.actualMin,
            startedAt: DateTime.parse(f.startedAt),
            endedAt: DateTime.parse(f.endedAt),
            verified: f.verified,
            unverifiedReason: f.unverifiedReason,
          ),
      ],
      habits: [
        for (final h in habits)
          HabitInfo(
            id: h.id,
            name: h.name,
            verified: h.verified,
            rule: h.ruleJson == null ? null : decodeMap(h.ruleJson!),
            weekdays: [
              for (final d in (jsonDecode(h.weekdaysJson) as List))
                (d as num).toInt(),
            ],
            createdOn: h.createdOn,
            archived: h.archived,
          ),
      ],
      habitChecks: [
        for (final c in habitChecks)
          HabitCheckInfo(
            habitId: c.habitId,
            date: c.date,
            passed: c.passed,
            source: c.source,
          ),
      ],
      quests: [
        for (final q in quests)
          QuestInfo(
            id: q.id,
            scope: q.scope,
            periodStart: q.periodStart,
            periodEnd: q.periodEnd,
            slot: q.slot,
            type: q.type,
            title: q.title,
            params: decodeMap(q.paramsJson),
            target: q.target,
            progress: q.progress,
            status: q.status,
            completedOn: q.completedOn,
          ),
      ],
      todos: [
        for (final t in todos)
          TodoInfo(
            id: t.id,
            title: t.title,
            category: t.category,
            size: t.size,
            kind: t.kind,
            skillId: t.skillId,
            linkRule: t.linkRuleJson == null
                ? null
                : decodeMap(t.linkRuleJson!),
            dueOn: t.dueOn,
            doneAt: t.doneAt == null ? null : DateTime.parse(t.doneAt!),
            createdAt: DateTime.parse(t.createdAt),
          ),
      ],
      ledger: [
        for (final l in ledger)
          LedgerEntry(
            eventId: l.eventId,
            skillId: l.skillId,
            day: l.day,
            effXp: l.effXp,
            awardedXp: l.awardedXp,
            ghostXp: l.ghostXp,
          ),
      ],
    );
  }

  /// The level-up waiting to be shown, if any.
  Future<LevelUp?> pendingLevelUp() async {
    final s = await _state();
    return s?.pendingLevelUpJson == null
        ? null
        : LevelUp.fromJsonString(s!.pendingLevelUpJson!);
  }

  Future<void> acknowledgeLevelUp() async {
    final s = await _state();
    if (s == null || s.pendingLevelUpJson == null) {
      return;
    }
    final pending = LevelUp.fromJsonString(s.pendingLevelUpJson!);
    await (_db.update(_db.cacheState)..where((t) => t.id.equals(1))).write(
      CacheStateCompanion(
        acknowledgedLevel: Value(pending.to),
        pendingLevelUpJson: const Value(null),
      ),
    );
  }

  /// Pulls the projection and swaps the cache. Throws if the network read fails; the old cache stays.
  Future<ProjectionData> refresh() async {
    final remote = await _remote.fetch();
    final old = await _state();
    final sameOwner = old != null && old.ownerUserId == remote.userId;
    final before = sameOwner ? await read() : null;

    await _db.transaction(() async {
      if (!sameOwner) {
        await _db.wipeUserData();
      }
      for (final t in <TableInfo<Table, dynamic>>[
        _db.cachedCharacter,
        _db.cachedSkillCatalog,
        _db.cachedUserSkills,
        _db.cachedSnapshots,
        _db.cachedSignals,
        _db.cachedSources,
        _db.cachedEvents,
        _db.cachedLedger,
        _db.cachedHabits,
        _db.cachedHabitChecks,
        _db.cachedQuests,
        _db.cachedTodos,
        _db.cachedOnboarding,
        _db.cachedTrainingProgress,
        _db.cachedCosmetics,
        _db.cachedTrialResults,
        _db.cachedFocusSessions,
        _db.cachedUserClasses,
        _db.cachedAchievements,
        _db.cachedPatchNotes,
        _db.cachedCatalogs,
        _db.cachedInnStays,
      ]) {
        await _db.customStatement('DELETE FROM ${t.actualTableName}');
      }
      await _write(remote);
      await _db
          .into(_db.cacheState)
          .insertOnConflictUpdate(
            CacheStateCompanion(
              id: const Value(1),
              ownerUserId: Value(remote.userId),
              displayName: Value(remote.displayName),
              projectedAt: Value(remote.projectedAt),
              syncedAt: Value(_now().toUtc().toIso8601String()),
              rulesVersion: Value(remote.rulesVersion),
              rulesJson: Value(
                remote.rules == null ? null : jsonEncode(remote.rules),
              ),
              acknowledgedLevel: Value(
                sameOwner ? old.acknowledgedLevel : null,
              ),
              pendingLevelUpJson: Value(
                sameOwner ? old.pendingLevelUpJson : null,
              ),
            ),
          );
    });

    final after = (await read())!;
    await _updateLevelUp(sameOwner ? old : null, before, after);
    return after;
  }

  Future<void> _updateLevelUp(
    CacheStateData? old,
    ProjectionData? before,
    ProjectionData after,
  ) async {
    final level = after.character?.level;
    if (level == null) {
      return;
    }
    final acknowledged = old?.acknowledgedLevel;
    final row = _db.update(_db.cacheState)..where((t) => t.id.equals(1));
    if (acknowledged == null) {
      // First sync for this user: remember the level, celebrate nothing.
      await row.write(CacheStateCompanion(acknowledgedLevel: Value(level)));
      return;
    }
    if (level < acknowledged) {
      // A rules change can lower a level: never celebrate, just follow it down.
      await row.write(
        CacheStateCompanion(
          acknowledgedLevel: Value(level),
          pendingLevelUpJson: const Value(null),
        ),
      );
      return;
    }
    final up = detectLevelUp(
      acknowledged: acknowledged,
      before: before,
      after: after,
    );
    if (up != null) {
      await row.write(
        CacheStateCompanion(pendingLevelUpJson: Value(up.toJsonString())),
      );
    }
  }

  Future<void> _write(RemoteProjection r) async {
    final c = r.character;
    if (c != null) {
      await _db
          .into(_db.cachedCharacter)
          .insert(
            CachedCharacterCompanion.insert(
              id: const Value(1),
              totalXp: _d(c['total_xp']),
              level: c['level'] as int,
              levelFloorXp: _d(c['level_floor_xp']),
              nextLevelXp: Value(_dn(c['next_level_xp'])),
              restedPool: _d(c['rested_pool']),
              taskXpToday: _d(c['task_xp_today']),
            ),
          );
    }
    await _db.batch((b) {
      b.insertAll(_db.cachedSkillCatalog, [
        for (final s in r.catalog)
          CachedSkillCatalogCompanion.insert(
            id: s['id'] as String,
            name: s['name'] as String,
            family: s['family'] as String,
          ),
      ]);
      b.insertAll(_db.cachedUserSkills, [
        for (final s in r.userSkills)
          CachedUserSkillsCompanion.insert(
            skillId: s['skill_id'] as String,
            totalXp: _d(s['total_xp']),
            verifiedXp: _d(s['verified_xp']),
            ghostXp: _d(s['ghost_xp']),
            level: s['level'] as int,
            levelFloorXp: _d(s['level_floor_xp']),
            nextLevelXp: Value(_dn(s['next_level_xp'])),
          ),
      ]);
      b.insertAll(_db.cachedSnapshots, [
        for (final s in r.snapshots)
          CachedSnapshotsCompanion.insert(
            date: s['date'] as String,
            attr: s['attr'] as String,
            effort: Value(_dn(s['effort'])),
            capability: Value(_dn(s['capability'])),
            raw: _d(s['raw']),
            shown: _d(s['shown']),
            peak: _d(s['peak']),
            floor: Value(_dn(s['floor'])),
            reasonJson: jsonEncode(s['reason']),
          ),
      ]);
      b.insertAll(_db.cachedSignals, [
        for (final s in r.signals)
          CachedSignalsCompanion.insert(
            id: s['id'] as String,
            attr: s['attr'] as String,
            kind: s['kind'] as String,
            value: _d(s['value']),
            percentile: _d(s['percentile']),
            measuredAt: s['measured_at'] as String,
          ),
      ]);
      b.insertAll(_db.cachedSources, [
        for (final s in r.sources)
          CachedSourcesCompanion.insert(
            id: s['id'] as String,
            kind: s['kind'] as String,
            status: s['status'] as String,
            lastSyncAt: Value(s['last_sync_at'] as String?),
          ),
      ]);
      b.insertAll(_db.cachedEvents, [
        for (final e in r.events)
          CachedEventsCompanion.insert(
            id: e['id'] as String,
            kind: e['kind'] as String,
            activity: Value(e['activity'] as String?),
            startAt: e['start_at'] as String,
            endAt: e['end_at'] as String,
            quantityJson: jsonEncode(e['quantity'] ?? const {}),
            tier: e['tier'] as String,
            holdReason: Value(e['hold_reason'] as String?),
            merged: e['event_links'] != null,
            proofRef: Value(e['proof_ref'] as String?),
            sourceKind: Value((e['sources'] as Map?)?['kind'] as String?),
          ),
      ]);
      b.insertAll(_db.cachedHabits, [
        for (final h in r.habits)
          CachedHabitsCompanion.insert(
            id: h['id'] as String,
            name: h['name'] as String,
            verified: h['verified'] as bool,
            ruleJson: Value(h['rule'] == null ? null : jsonEncode(h['rule'])),
            weekdaysJson: jsonEncode(h['weekdays']),
            createdOn: h['created_on'] as String,
            archived: h['archived_at'] != null,
          ),
      ]);
      b.insertAll(_db.cachedHabitChecks, [
        for (final c in r.habitChecks)
          CachedHabitChecksCompanion.insert(
            habitId: c['habit_id'] as String,
            date: c['date'] as String,
            passed: c['passed'] as bool,
            source: c['source'] as String,
          ),
      ]);
      b.insertAll(_db.cachedQuests, [
        for (final q in r.quests)
          CachedQuestsCompanion.insert(
            id: q['id'] as String,
            scope: q['scope'] as String,
            periodStart: q['period_start'] as String,
            periodEnd: q['period_end'] as String,
            slot: (q['slot'] as num).toInt(),
            type: q['type'] as String,
            title: q['title'] as String,
            paramsJson: jsonEncode(q['params'] ?? const {}),
            target: _d(q['target']),
            progress: _d(q['progress']),
            status: q['status'] as String,
            completedOn: Value(q['completed_on'] as String?),
          ),
      ]);
      b.insertAll(_db.cachedTodos, [
        for (final t in r.todos)
          CachedTodosCompanion.insert(
            id: t['id'] as String,
            title: t['title'] as String,
            category: t['category'] as String,
            size: t['size'] as String,
            kind: t['kind'] as String,
            skillId: Value(t['skill_id'] as String?),
            linkRuleJson: Value(
              t['link_rule'] == null ? null : jsonEncode(t['link_rule']),
            ),
            dueOn: Value(t['due_on'] as String?),
            doneAt: Value(t['done_at'] as String?),
            createdAt: t['created_at'] as String,
          ),
      ]);
      final p = r.profile;
      final st = r.state;
      b.insert(
        _db.cachedOnboarding,
        CachedOnboardingCompanion.insert(
          id: const Value(1),
          displayName: Value(p?['display_name'] as String?),
          avatarJson: jsonEncode(p?['avatar'] ?? const {}),
          focusGoalsJson: jsonEncode(p?['focus_goals'] ?? const []),
          targetClassId: Value(p?['target_class_id'] as String?),
          prologueCompletedAt: Value(st?['prologue_completed_at'] as String?),
          trainingStartedAt: Value(st?['training_started_at'] as String?),
          trainingBeforeJson: Value(
            st?['training_before'] == null
                ? null
                : jsonEncode(st!['training_before']),
          ),
          trainingFinishedAt: Value(st?['training_finished_at'] as String?),
          trainingDismissedAt: Value(st?['training_dismissed_at'] as String?),
          classesJson: Value(r.classes == null ? null : jsonEncode(r.classes)),
          mainClassId: Value(p?['main_class_id'] as String?),
          displayedTitle: Value(p?['displayed_title'] as String?),
        ),
      );
      b.insertAll(_db.cachedTrainingProgress, [
        for (final t in r.trainingProgress)
          CachedTrainingProgressCompanion.insert(
            chapter: Value((t['chapter'] as num).toInt()),
            status: t['status'] as String,
          ),
      ]);
      b.insertAll(_db.cachedCosmetics, [
        for (final c in r.cosmetics)
          CachedCosmeticsCompanion.insert(
            id: c['id'] as String,
            kind: c['kind'] as String,
          ),
      ]);
      b.insertAll(_db.cachedTrialResults, [
        for (final t in r.trialResults)
          CachedTrialResultsCompanion.insert(
            id: t['id'] as String,
            trial: t['trial'] as String,
            value: _d(t['value']),
            durationS: (t['duration_s'] as num).toInt(),
            vo2max: Value(_dn(t['vo2max'])),
            percentile: _d(t['percentile']),
            takenAt: t['taken_at'] as String,
          ),
      ]);
      b.insertAll(_db.cachedFocusSessions, [
        for (final f in r.focusSessions)
          CachedFocusSessionsCompanion.insert(
            id: f['id'] as String,
            tag: f['tag'] as String,
            skillId: f['skill_id'] as String,
            actualMin: _d(f['actual_min']),
            startedAt: f['started_at'] as String,
            endedAt: f['ended_at'] as String,
            verified: f['verified'] as bool,
            unverifiedReason: Value(f['unverified_reason'] as String?),
          ),
      ]);
      b.insertAll(_db.cachedInnStays, [
        for (final i in r.innStays)
          CachedInnStaysCompanion.insert(
            id: i['id'] as String,
            startDate: i['start_date'] as String,
            endDate: i['end_date'] as String,
          ),
      ]);
      b.insertAll(_db.cachedUserClasses, [
        for (final c in r.userClasses)
          CachedUserClassesCompanion.insert(
            classId: c['class_id'] as String,
            family: c['family'] as String,
            kind: c['kind'] as String,
            rank: (c['rank'] as num).toInt(),
            dormant: c['dormant'] as bool,
            dormantSince: Value(c['dormant_since'] as String?),
            heldSince: Value(c['held_since'] as String?),
            rankSince: Value(c['rank_since'] as String?),
            historyJson: jsonEncode(c['history'] ?? const []),
          ),
      ]);
      b.insertAll(_db.cachedAchievements, [
        for (final a in r.achievements)
          CachedAchievementsCompanion.insert(
            id: a['achievement_id'] as String,
            unlockedOn: a['unlocked_on'] as String,
          ),
      ]);
      b.insertAll(_db.cachedPatchNotes, [
        for (final n in r.patchNotes)
          CachedPatchNotesCompanion.insert(
            weekStart: n['week_start'] as String,
            json: jsonEncode(n['json']),
            openedAt: Value(n['opened_at'] as String?),
          ),
      ]);
      if (r.achievementCatalog != null) {
        b.insert(
          _db.cachedCatalogs,
          CachedCatalogsCompanion.insert(
            name: 'achievements',
            json: jsonEncode(r.achievementCatalog),
          ),
        );
      }
      b.insertAll(_db.cachedLedger, [
        for (final l in r.ledger)
          CachedLedgerCompanion.insert(
            eventId: Value(l['event_id'] as String?),
            skillId: l['skill_id'] as String,
            day: l['day'] as String,
            effXp: _d(l['eff_xp']),
            awardedXp: _d(l['awarded_xp']),
            ghostXp: _d(l['ghost_xp']),
          ),
      ]);
    });
  }

  static double _d(Object? v) => (v as num).toDouble();
  static double? _dn(Object? v) => (v as num?)?.toDouble();
}
