import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/app.dart';
import 'package:relife/core/cache/onboarding_service.dart';
import 'package:relife/core/config/env.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/db/app_database.dart';
import 'package:relife/core/onboarding_gate.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/prologue/create_character_screen.dart';
import 'package:relife/features/prologue/prologue_complete_screen.dart';
import 'package:relife/features/prologue/prologue_widgets.dart';
import 'package:relife/features/prologue/reveal_screen.dart';
import 'package:relife/features/training/chapter_screens.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_repository.dart';
import 'package:relife/features/training/finale_screen.dart';
import 'package:relife/features/training/training_hub_screen.dart';
import 'package:relife/features/status/status_screen.dart';
import 'package:relife/l10n/tutorial_strings.dart';

import '../support/fonts.dart';
import '../support/projection_fixture.dart';

class FakeOnboarding implements OnboardingService {
  final calls = <String>[];
  TrainingResult next = const TrainingResult();
  String? savedName;
  List<String>? savedGoals;

  @override
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  }) async {
    calls.add('save:$name');
    savedName = name;
    savedGoals = focusGoals;
  }

  @override
  Future<void> setTargetClass(String classId) async =>
      calls.add('class:$classId');
  @override
  Future<void> completePrologue() async => calls.add('prologue');
  @override
  Future<TrainingResult> training(String action, {int? chapter}) async {
    calls.add('training:$action${chapter == null ? '' : ':$chapter'}');
    return next;
  }
}

/// Boots a screen with a cached projection, the server unreachable, and a fake onboarding service.
Future<({ProviderContainer c, FakeOnboarding svc, ProjectionData? data})> boot(
  WidgetTester tester,
  String start, {
  void Function(Map<String, dynamic>)? tweak,
  bool seed = true,
  double height = 1500,
  Future<void> Function(TreasuryRepository)? treasury,
  Future<void> Function(AppDatabase)? before,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(390 * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    remote: FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
  );
  final data = seed ? await tester.runAsync(() => t.repo.refresh()) : null;
  t.remote.failWith = Exception('offline');
  if (before != null) await tester.runAsync(() => before(t.db));
  final svc = FakeOnboarding();
  final trDb = TreasuryDatabase(NativeDatabase.memory());
  addTearDown(trDb.close);
  final trRepo = TreasuryRepository(trDb);
  if (treasury != null) await tester.runAsync(() => treasury(trRepo));
  final c = ProviderContainer(
    overrides: [
      treasuryRepositoryProvider.overrideWithValue(trRepo),
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      onboardingServiceProvider.overrideWithValue(svc),
      appDatabaseProvider.overrideWithValue(t.db),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, s) =>
            StatusScreen(tour: s.uri.queryParameters['tour'] == '1'),
      ),
      GoRoute(
        path: '/create',
        builder: (_, _) => const CreateCharacterScreen(),
      ),
      GoRoute(
        path: '/equip',
        builder: (_, _) => const Scaffold(body: Text('EQUIP')),
      ),
      GoRoute(path: '/reveal', builder: (_, _) => const RevealScreen()),
      GoRoute(
        path: '/prologue-complete',
        builder: (_, _) => const PrologueCompleteScreen(),
      ),
      GoRoute(path: '/training', builder: (_, _) => const TrainingHubScreen()),
      GoRoute(
        path: '/training/finale',
        builder: (_, _) => const FinaleScreen(),
      ),
      GoRoute(
        path: '/training/:n',
        builder: (_, s) =>
            ChapterIntroScreen(chapter: int.parse(s.pathParameters['n']!)),
      ),
      GoRoute(
        path: '/training/:n/checklist',
        builder: (_, s) =>
            ChapterChecklistScreen(chapter: int.parse(s.pathParameters['n']!)),
      ),
      GoRoute(
        path: '/training/:n/reward',
        builder: (_, s) =>
            ChapterRewardScreen(chapter: int.parse(s.pathParameters['n']!)),
      ),
      GoRoute(
        path: '/habit/new',
        builder: (_, _) => const Scaffold(body: Text('NEWHABIT')),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(theme: buildReTheme(), routerConfig: router),
    ),
  );
  await settle(tester);
  return (c: c, svc: svc, data: data);
}

Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void prologueOpen(Map<String, dynamic> j) =>
    (j['state'] as Map)['prologue_completed_at'] = null;

void main() {
  group('onboarding gate', () {
    test(
      'a signed-in user with no character, or an unfinished Prologue, is held in the Prologue',
      () async {
        Future<GateState> gateFor(
          void Function(Map<String, dynamic>)? tweak,
        ) async {
          final t = newRepo(
            remote: FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
          );
          await t.repo.refresh();
          final c = ProviderContainer(
            overrides: [
              currentUserIdProvider.overrideWithValue('u-sample'),
              projectionRepositoryProvider.overrideWithValue(t.repo),
              appEnvProvider.overrideWithValue(
                const AppEnv(
                  flavor: 'dev',
                  supabaseUrl: 'http://127.0.0.1',
                  supabaseAnonKey: 'k',
                ),
              ),
            ],
          );
          addTearDown(c.dispose);
          await c.read(projectionProvider.future);
          return c.read(onboardingGateProvider);
        }

        expect(await gateFor(null), GateState.ready);
        expect(await gateFor(prologueOpen), GateState.inPrologue);
        expect(
          await gateFor((j) {
            prologueOpen(j);
            (j['profile'] as Map)['display_name'] = null;
          }),
          GateState.needsCharacter,
        );
      },
    );

    test('the router sends each state to the right place', () {
      String? go(GateState g, String loc, {bool signedIn = true}) {
        return computeRedirect(
          hasBackend: true,
          isDev: false,
          signedIn: signedIn,
          gate: g,
          location: loc,
        );
      }

      expect(go(GateState.loading, '/'), '/splash');
      expect(go(GateState.unreachable, '/log'), '/splash');
      expect(go(GateState.needsCharacter, '/'), '/create');
      expect(go(GateState.needsCharacter, '/create'), isNull);
      expect(
        go(GateState.inPrologue, '/'),
        '/equip',
        reason: 'mid-Prologue relaunch goes back to the Prologue',
      );
      expect(go(GateState.inPrologue, '/quests'), '/equip');
      expect(go(GateState.inPrologue, '/reveal'), isNull);
      expect(go(GateState.inPrologue, '/import'), isNull);
      expect(go(GateState.ready, '/login'), '/');
      expect(go(GateState.ready, '/splash'), '/');
      expect(go(GateState.ready, '/training'), isNull);
      expect(go(GateState.ready, '/', signedIn: false), '/welcome');
    });
  });

  group('Create character', () {
    testWidgets('needs a name, caps goals at three, and saves them', (
      tester,
    ) async {
      final env = await boot(
        tester,
        '/create',
        tweak: (j) {
          prologueOpen(j);
          (j['profile'] as Map)['display_name'] = null;
          (j['profile'] as Map)['focus_goals'] = <String>[];
        },
      );
      final cont = find.widgetWithText(DarkPrimaryButton, 'Continue');
      expect(find.text('Create your character'), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(
        tester.widget<DarkPrimaryButton>(cont).onPressed,
        isNull,
        reason: 'a name is required',
      );
      expect(
        find.textContaining('Scan'),
        findsNothing,
        reason: 'the face scan is v2',
      );

      await tester.enterText(find.byType(TextField), 'Rachman');
      for (final g in [
        'Get stronger',
        'Build endurance',
        'Learn more',
        'Make things',
      ]) {
        await tester.tap(find.text(g));
      }
      await tester.pump();
      expect(
        find.text('3 / 3'),
        findsOneWidget,
        reason: 'a fourth goal is ignored',
      );
      await tester.tap(cont);
      await settle(tester, rounds: 3);
      expect(env.svc.savedName, 'Rachman');
      expect(env.svc.savedGoals, ['STR', 'AGI', 'INT']);
    });
  });

  group('Reveal', () {
    testWidgets(
      'shows real numbers, "??" only when both halves are empty, and Training wording',
      (tester) async {
        final env = await boot(tester, '/reveal', tweak: prologueOpen);
        expect(find.text('Your stats are in.'), findsOneWidget);
        expect(
          find.textContaining('Level ${env.data!.character!.level}'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Placement Week'),
          findsNothing,
          reason: 'superseded by Training (decision 25)',
        );
        // INT has no activity at all: both halves empty -> "??". AGI has a number and a signal.
        expect(find.text('??'), findsWidgets);
        expect(
          find.text('${env.data!.latest('AGI')!.shown.round()}'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Unrated · needs a Trial or a wearable'),
          findsWidgets,
        );
      },
    );
  });

  group('Prologue complete', () {
    testWidgets(
      'finishing completes the Prologue once and goes to Training; skipping also dismisses Training',
      (tester) async {
        final env = await boot(
          tester,
          '/prologue-complete',
          tweak: prologueOpen,
        );
        expect(find.text('Prologue complete'), findsOneWidget);
        expect(find.text('Step 5 of 5'), findsOneWidget);
        expect(find.textContaining('2× XP for 7 days'), findsOneWidget);
        expect(find.textContaining('Rested XP pool'), findsOneWidget);
        expect(
          find.textContaining('1.2×'),
          findsNothing,
          reason: 'no Rested multiplier is claimed while it is 1.0',
        );
        await tester.tap(find.text(TutorialStrings.doneStart));
        await settle(tester, rounds: 4);
        expect(env.svc.calls, ['prologue']);
        expect(find.text('Training'), findsWidgets);
      },
    );

    testWidgets(
      '"Skip to my status window" completes the Prologue, dismisses Training and lands on Status',
      (tester) async {
        final env = await boot(
          tester,
          '/prologue-complete',
          tweak: prologueOpen,
        );
        await tester.tap(find.text(TutorialStrings.doneSkip));
        await settle(tester, rounds: 4);
        expect(env.svc.calls, ['prologue', 'training:dismiss']);
        expect(find.byType(StatusScreen), findsOneWidget);
      },
    );
  });

  /// Switches chapters 2 and 3 back off, the way the rules did before Trials and focus sessions shipped.
  void lockTrialChapters(Map<String, dynamic> j) {
    for (final c
        in ((j['rules'] as Map)['training'] as Map)['chapters'] as List) {
      if (c['n'] == 2 || c['n'] == 3) {
        c['available'] = false;
        c['arrives'] = c['n'] == 2 ? 'Trials' : 'focus sessions';
      }
    }
  }

  group('Training hub', () {
    testWidgets('lists all six chapters, every one of them playable (M6)', (
      tester,
    ) async {
      await boot(tester, '/training');
      for (final c in TutorialStrings.chapters.values) {
        expect(find.text(c.title), findsOneWidget);
      }
      expect(find.textContaining('Arrives with'), findsNothing);
      expect(
        find.text('Cleared'),
        findsNWidgets(2),
        reason: 'chapters 1 and 4 are cleared in the sample',
      );
      expect(find.text('2 / 6'), findsOneWidget);
      expect(find.text('FIRST QUESTS · NO DEADLINE'), findsOneWidget);
    });

    testWidgets(
      'a chapter the rules switch off is locked and says what unlocks it',
      (tester) async {
        await boot(tester, '/training', tweak: lockTrialChapters);
        expect(find.text('Arrives with Trials'), findsOneWidget);
        expect(find.text('Arrives with focus sessions'), findsOneWidget);
        expect(
          find.text('2 / 4'),
          findsOneWidget,
          reason: 'only the available chapters count',
        );
      },
    );

    testWidgets('Finish needs every available chapter cleared or skipped', (
      tester,
    ) async {
      final env = await boot(tester, '/training');
      final finish = find.widgetWithText(
        DarkPrimaryButton,
        TutorialStrings.hubFinish,
      );
      expect(tester.widget<DarkPrimaryButton>(finish).onPressed, isNull);

      await tester.runAsync(() async {}); // keep the harness honest
      final env2 = await boot(
        tester,
        '/training',
        tweak: (j) => (j['training_progress'] as List).addAll([
          {'chapter': 2, 'status': 'cleared'},
          {'chapter': 3, 'status': 'cleared'},
          {'chapter': 5, 'status': 'skipped'},
          {'chapter': 6, 'status': 'cleared'},
        ]),
      );
      final finish2 = find.widgetWithText(
        DarkPrimaryButton,
        TutorialStrings.hubFinish,
      );
      expect(tester.widget<DarkPrimaryButton>(finish2).onPressed, isNotNull);
      await tester.tap(finish2);
      await settle(tester, rounds: 4);
      expect(env2.svc.calls, contains('training:finish'));
      expect(env.svc.calls.where((c) => c.contains('finish')), isEmpty);
    });

    testWidgets('skipping the whole of Training lands on Status', (
      tester,
    ) async {
      final env = await boot(tester, '/training');
      await tester.tap(find.text(TutorialStrings.hubSkip));
      await settle(tester, rounds: 4);
      expect(env.svc.calls, contains('training:dismiss'));
      expect(find.byType(StatusScreen), findsOneWidget);
    });

    testWidgets(
      'tapping a locked chapter does nothing; an open one opens its intro',
      (tester) async {
        await boot(tester, '/training', tweak: lockTrialChapters);
        await tester.tap(find.text('Prove it'));
        await settle(tester, rounds: 2);
        expect(find.text('CHAPTER 2'), findsNothing);
        await tester.tap(find.text('Pick a path'));
        await settle(tester, rounds: 3);
        expect(find.text('CHAPTER 5'), findsOneWidget);
        expect(find.text('Future You'), findsWidgets);
      },
    );
  });

  group('Chapters', () {
    testWidgets('skipping a chapter records a skip and returns to the hub', (
      tester,
    ) async {
      final env = await boot(tester, '/training/5');
      await tester.tap(find.text(TutorialStrings.introSkip));
      await settle(tester, rounds: 4);
      expect(env.svc.calls, ['training:skip:5']);
      expect(find.text('Training'), findsWidgets);
    });

    testWidgets(
      'chapter 5: choosing a class ticks the step from real data; the reward needs it',
      (tester) async {
        final env = await boot(
          tester,
          '/training/5/checklist',
          tweak: (j) => (j['profile'] as Map)['target_class_id'] = null,
        );
        final claim = find.widgetWithText(
          ReButton,
          TutorialStrings.checklistClaim,
        );
        expect(
          tester.widget<ReButton>(claim).onPressed,
          isNull,
          reason: 'no target class yet',
        );
        await tester.tap(find.text('Builder'));
        await settle(tester, rounds: 3);
        expect(env.svc.calls, contains('class:builder'));
      },
    );

    testWidgets(
      'chapter 4: a verified habit completes every step; claiming asks the server',
      (tester) async {
        final env = await boot(tester, '/training/4/checklist');
        expect(find.text('3 / 3'), findsOneWidget);
        expect(find.textContaining('Tonight it checks itself'), findsOneWidget);
        await tester.tap(find.text(TutorialStrings.checklistClaim));
        await settle(tester, rounds: 4);
        expect(env.svc.calls, ['training:clear:4']);
        expect(find.text('CHAPTER 4 CLEARED'), findsOneWidget);
        expect(find.text(TutorialStrings.rewardBadge), findsOneWidget);
        expect(find.textContaining('+100 saved'), findsOneWidget);
      },
    );

    testWidgets(
      'a refusal from the server is shown and the chapter is not marked cleared',
      (tester) async {
        final env = await boot(tester, '/training/4/checklist');
        env.svc.next = const TrainingResult(error: 'not_ready');
        await tester.tap(find.text(TutorialStrings.checklistClaim));
        await settle(tester, rounds: 4);
        expect(
          find.text('Not done yet. Finish the steps first.'),
          findsOneWidget,
        );
        expect(find.text('CHAPTER 4 CLEARED'), findsNothing);
      },
    );

    testWidgets(
      'chapter 6: the to-do ticks from real data, the expense and the privacy centre from this phone',
      (tester) async {
        await boot(tester, '/training/6/checklist');
        expect(
          find.text('1 / 3'),
          findsOneWidget,
          reason:
              'a to-do exists in the sample; no expense, no privacy centre yet',
        );
        expect(find.text('Log an expense'), findsWidgets);
        expect(find.text('Open the privacy center'), findsWidgets);
      },
    );

    testWidgets('chapter 6: an expense logged on the phone ticks its step', (
      tester,
    ) async {
      await boot(
        tester,
        '/training/6/checklist',
        treasury: (r) =>
            r.addTransaction(kind: 'expense', amount: 15000, categoryId: 1),
      );
      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets(
      'chapter 6 is complete once the privacy centre has been opened too',
      (tester) async {
        await boot(
          tester,
          '/training/6/checklist',
          treasury: (r) =>
              r.addTransaction(kind: 'expense', amount: 15000, categoryId: 1),
          before: (db) => db.setMeta('training.privacy_opened', '1'),
        );
        expect(find.text('3 / 3'), findsOneWidget);
        final claim = tester.widget<ReButton>(
          find.widgetWithText(ReButton, 'Claim chapter reward'),
        );
        expect(claim.onPressed, isNotNull);
      },
    );
  });

  group('Finale', () {
    testWidgets(
      'placement table compares the values stored when Training started with now',
      (tester) async {
        final env = await boot(tester, '/training/finale');
        expect(find.textContaining('TRAINING COMPLETE'), findsOneWidget);
        expect(
          find.textContaining('Builder'),
          findsOneWidget,
          reason: 'the chosen target class',
        );
        final before = env.data!.onboarding!.trainingBefore;
        expect(before['AGI'], 40);
        final nowAgi = env.data!.latest('AGI')!.shown.round();
        expect(find.text('$nowAgi'), findsWidgets);
        expect(find.text('+${nowAgi - 40}'), findsOneWidget);
        expect(find.text(TutorialStrings.finaleStart), findsOneWidget);
      },
    );
  });

  group('Coach marks on the real Status screen', () {
    testWidgets(
      'three steps over the live widgets; finishing clears chapter 1, skipping does not',
      (tester) async {
        final env = await boot(tester, '/?tour=1', height: 900);
        expect(find.text(TutorialStrings.tourSteps[0].title), findsOneWidget);
        expect(
          find.text('Rachman'),
          findsOneWidget,
          reason: 'the real status card sits under the scrim',
        );
        await tester.tap(find.text(TutorialStrings.tourNext));
        await settle(tester, rounds: 3);
        expect(find.text(TutorialStrings.tourSteps[1].title), findsOneWidget);
        await tester.tap(find.text(TutorialStrings.tourNext));
        await settle(tester, rounds: 3);
        expect(find.text(TutorialStrings.tourSteps[2].title), findsOneWidget);
        await tester.tap(find.text(TutorialStrings.tourDone));
        await settle(tester, rounds: 4);
        expect(env.svc.calls, ['training:clear:1']);
      },
    );

    testWidgets('skipping the tour returns to Training without clearing', (
      tester,
    ) async {
      final env = await boot(tester, '/?tour=1', height: 900);
      await tester.tap(find.text(TutorialStrings.tourSkip));
      await settle(tester, rounds: 4);
      expect(env.svc.calls, isEmpty);
      expect(find.text('Training'), findsWidgets);
    });
  });
}
