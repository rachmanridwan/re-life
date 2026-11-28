import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/auth/auth_providers.dart';
import 'package:relife/core/cache/onboarding_service.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/config/env.dart';
import 'package:relife/core/health/health_providers.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/prologue/create_character_screen.dart';
import 'package:relife/features/prologue/equip_gear_screen.dart';
import 'package:relife/features/prologue/import_history_screen.dart';
import 'package:relife/features/prologue/prologue_complete_screen.dart';
import 'package:relife/features/prologue/reveal_screen.dart';

import 'support/fakes.dart';
import 'support/fonts.dart';
import 'support/projection_fixture.dart';

// ROADMAP M10: "VoiceOver can complete the Prologue". The Prologue is driven only through the accessibility
// tree, the way VoiceOver does: find a node by its spoken label, check it is announced as a button (or a text
// field), and activate it. If a step has no usable label or is not exposed as an action, this test cannot pass.

class _Onboarding implements OnboardingService {
  final calls = <String>[];
  @override
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  }) async => calls.add('save:$name:${focusGoals.join(',')}');
  @override
  Future<void> setTargetClass(String classId) async {}
  @override
  Future<void> completePrologue() async => calls.add('prologue');
  @override
  Future<TrainingResult> training(String action, {int? chapter}) async {
    calls.add('training:$action');
    return const TrainingResult();
  }
}

Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets(
    'a VoiceOver user can get from Create character to the end of the Prologue',
    (tester) async {
      final handle = tester.ensureSemantics();
      await loadAppFonts();
      tester.view.physicalSize = const Size(390 * 3, 1500 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final t = newRepo(
        now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
        remote: FakeProjectionRemote(
          () => sampleRemote(
            tweak: (j) => (j['state'] as Map)['prologue_completed_at'] = null,
          ),
        ),
      );
      await tester.runAsync(() => t.repo.refresh());
      final svc = _Onboarding();
      final c = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(
              flavor: 'dev',
              supabaseUrl: 'http://127.0.0.1',
              supabaseAnonKey: 'k',
            ),
          ),
          currentUserIdProvider.overrideWithValue('u-sample'),
          projectionRepositoryProvider.overrideWithValue(t.repo),
          appDatabaseProvider.overrideWithValue(t.db),
          onboardingServiceProvider.overrideWithValue(svc),
          authRepositoryProvider.overrideWithValue(FakeAuth()),
          healthReaderProvider.overrideWithValue(
            FakeReader(
              (from, to) => [
                workout('w1', to.subtract(const Duration(days: 3))),
              ],
            ),
          ),
          healthBackendProvider.overrideWithValue(FakeHealthBackend()),
        ],
      );
      addTearDown(c.dispose);
      final router = GoRouter(
        initialLocation: '/create',
        routes: [
          GoRoute(
            path: '/create',
            builder: (_, _) => const CreateCharacterScreen(),
          ),
          GoRoute(path: '/equip', builder: (_, _) => const EquipGearScreen()),
          GoRoute(
            path: '/import',
            builder: (_, _) => const ImportHistoryScreen(),
          ),
          GoRoute(path: '/reveal', builder: (_, _) => const RevealScreen()),
          GoRoute(
            path: '/prologue-complete',
            builder: (_, _) => const PrologueCompleteScreen(),
          ),
          GoRoute(
            path: '/training',
            builder: (_, _) => const Scaffold(body: Text('TRAINING')),
          ),
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('HOME')),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp.router(
            theme: buildReTheme(),
            routerConfig: router,
          ),
        ),
      );
      await settle(tester);

      // The node a screen reader would land on for [label], checked to be announced as a button.
      SemanticsNode button(Pattern label) {
        final f = find.semantics.byLabel(label);
        expect(f, findsAtLeastNWidgets(1), reason: 'VoiceOver finds "$label"');
        final node = f.evaluate().firstWhere(
          (n) => n.flagsCollection.isButton,
          orElse: () => fail('"$label" is not announced as a button'),
        );
        return node;
      }

      // What VoiceOver does on a double tap: perform the node's default action.
      Future<void> activate(Pattern label) async {
        final node = button(label);
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
          reason: '"$label" can be activated',
        );
        tester.semantics.tap(
          find.semantics.byPredicate(
            (n) =>
                n.flagsCollection.isButton &&
                RegExp(
                  label is RegExp
                      ? label.pattern
                      : '^${RegExp.escape(label as String)}\$',
                ).hasMatch(n.label),
          ),
        );
        await settle(tester, rounds: 6);
      }

      // 1. Create character: the name field is a labelled text field, goals are selectable, Continue is a button
      final fields = find.semantics.byFlag(SemanticsFlag.isTextField);
      expect(
        fields,
        findsAtLeastNWidgets(1),
        reason: 'the name is a text field',
      );
      expect(
        fields.evaluate().first.label,
        isNotEmpty,
        reason: 'and it has a label',
      );
      final field = fields.evaluate().first;
      expect(
        field.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'a double tap focuses it',
      );
      tester.semantics.tap(find.semantics.byFlag(SemanticsFlag.isTextField));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'Rachman',
      ); // the keyboard VoiceOver types with
      await settle(tester, rounds: 2);
      await activate(RegExp('^Get stronger'));
      await activate(RegExp('^Learn more'));
      tester.semantics.tap(find.semantics.byLabel('Continue'));
      await settle(tester, rounds: 4);
      expect(svc.calls.single, startsWith('save:Rachman:'));

      // 2. Equip gear: connect Apple Health, then import
      await activate(RegExp(r'^Apple Health\. .*Connect$'));
      await settle(tester, rounds: 8);
      await activate('Import my history');

      // 3. Import finishes and offers Continue
      await settle(tester, rounds: 14);
      await activate('Continue');

      // 4. Reveal
      expect(
        find.semantics.byLabel(
          RegExp('Your stats are in|Unrated stats unlock'),
        ),
        findsAtLeastNWidgets(1),
        reason: 'the reveal announces itself',
      );
      await activate('Continue');

      // 5. Prologue complete: the main action
      await activate(RegExp('^Start Training'));
      expect(svc.calls, contains('prologue'));
      expect(find.text('TRAINING'), findsOneWidget);
      handle.dispose();
    },
  );
}
