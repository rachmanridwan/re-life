@Tags(['live'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/cache/measure_service.dart';
import 'package:relife/core/cache/projection_remote.dart';
import 'package:relife/core/cache/projection_repository.dart';
import 'package:relife/core/db/app_database.dart';
import 'package:relife/features/focus/focus_tracker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The real `SupabaseProjectionRemote` against the LOCAL stack (never a hosted project).
///
///   supabase start && supabase functions serve --no-verify-jwt
///   flutter test test/core/remote_live_test.dart --dart-define=LIVE_URL=http://127.0.0.1:54421 \
///     --dart-define=LIVE_KEY=THE_PUBLISHABLE_KEY
///
/// Skipped unless both are given. The other tests use a fake remote, so only this one proves that the
/// app asks for every table it later reads (a missing query once read a result that was never fetched).
const _url = String.fromEnvironment('LIVE_URL');
const _key = String.fromEnvironment('LIVE_KEY');

void main() {
  final enabled = _url.isNotEmpty && _key.isNotEmpty;

  test(
    'the live fetch returns every table the cache reads, and the cache accepts it',
    () async {
      HttpOverrides.global = null; // flutter_test blocks real HTTP by default
      final client = SupabaseClient(
        _url,
        _key,
        authOptions: const AuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
      final auth = await client.auth.signUp(
        email: 'live-${DateTime.now().microsecondsSinceEpoch}@example.com',
        password: 'correct-horse-battery',
      );
      final uid = auth.user!.id;

      await client.from('profiles').insert({
        'id': uid,
        'tz': 'Asia/Jakarta',
        'display_name': 'Live',
        'focus_goals': ['AGI'],
        'birth_year': 1996,
        'sex_for_norms': 'male',
      });
      await client.from('todos').insert({
        'user_id': uid,
        'title': 'Call landlord',
        'category': 'life',
        'size': 'M',
        'kind': 'plain',
      });
      await client.from('habits').insert({
        'user_id': uid,
        'name': 'Walk',
        'verified': true,
        'rule': {'type': 'steps_min', 'steps': 5000},
      });
      await client.functions.invoke('prologue', body: {'action': 'complete'});

      final svc = SupabaseMeasureService(client);
      final now = DateTime.now().toUtc();
      final focus = await svc.submitFocus(
        FocusReport(
          tag: 'study',
          plannedMin: 3,
          startedAt: now.subtract(const Duration(minutes: 20)),
          endedAt: now.subtract(const Duration(minutes: 17)),
          interruptions: const [],
        ),
        newClientId(),
      );
      expect(focus.ok, isTrue, reason: '${focus.error} ${focus.reason}');
      final trial = await svc.submitTrial(
        trial: 'pushups',
        clientId: newClientId(),
        value: 24,
        durationS: 60,
        confidence: 0.9,
      );
      expect(trial.ok, isTrue, reason: '${trial.error} ${trial.reason}');

      final remote = SupabaseProjectionRemote(client);
      final r = await remote.fetch();
      expect(r.userId, uid);
      expect(r.displayName, 'Live');
      expect(r.rules, isNotNull);
      expect(r.character, isNotNull);
      expect(r.todos, hasLength(1));
      expect(r.habits, hasLength(1));
      expect(r.quests, isNotEmpty);
      expect(r.cosmetics, isNotEmpty);
      expect(r.classes, isNotNull);
      expect(r.profile?['focus_goals'], ['AGI']);
      expect(r.state?['prologue_completed_at'], isNotNull);
      expect(r.trialResults, hasLength(1));
      expect(r.trialResults.single['trial'], 'pushups');
      expect(r.focusSessions, hasLength(1));
      expect(r.focusSessions.single['verified'], true);
      expect(
        r.signals,
        hasLength(1),
        reason: 'the push-up Trial stored an STR capability signal',
      );
      expect(r.events.map((e) => e['kind']), containsAll(['trial', 'focus']));
      expect(r.achievementCatalog, isNotNull);
      expect(
        r.achievements.map((a) => a['achievement_id']),
        contains('tut_prologue'),
      );
      expect(r.patchNotes, isEmpty, reason: 'no completed week yet');
      expect(r.profile, containsPair('main_class_id', null));

      // ...and the cache layer takes exactly those shapes.
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ProjectionRepository(db: db, remote: remote);
      final data = await repo.refresh();
      expect(data.todos, hasLength(1));
      expect(data.habits, hasLength(1));
      expect(data.latestTrial('pushups')!.value, 24);
      expect(data.focusSessions.single.verified, isTrue);
      expect(data.onboarding?.prologueCompletedAt, isNotNull);
      expect(data.achievementCatalog, hasLength(30));
      expect(data.unlocked, contains('tut_prologue'));
      expect(data.chapters.firstWhere((c) => c.n == 2).available, isTrue);
      await db.close();
      await client.dispose();
    },
    skip: enabled
        ? false
        : 'set LIVE_URL and LIVE_KEY to run against the local stack',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
