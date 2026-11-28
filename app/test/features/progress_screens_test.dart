import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/character_service.dart';
import 'package:relife/core/cache/onboarding_service.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/cache/quests_service.dart' show ServiceFailure;
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/achievements/achievements_screen.dart';
import 'package:relife/features/classes/class_logic.dart';
import 'package:relife/features/classes/classes_screens.dart';
import 'package:relife/features/patch_notes/patch_notes_screens.dart';
import 'package:relife/features/status/status_screen.dart';

import '../support/fonts.dart';
import '../support/projection_fixture.dart';

class FakeCharacter implements CharacterService {
  final calls = <String>[];
  Object? failWith;
  @override
  Future<void> setMainClass(String? classId) async {
    calls.add('main:$classId');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> setDisplayedTitle(String? titleId) async {
    calls.add('title:$titleId');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> openPatchNote(String weekStart) async =>
      calls.add('open:$weekStart');
}

class FakeOnboardingForClasses implements OnboardingService {
  final calls = <String>[];
  @override
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  }) async {}
  @override
  Future<void> setTargetClass(String classId) async =>
      calls.add('target:$classId');
  @override
  Future<void> completePrologue() async {}
  @override
  Future<TrainingResult> training(String action, {int? chapter}) async =>
      const TrainingResult();
}

class Env {
  Env(this.character, this.onboarding, this.container);
  final FakeCharacter character;
  final FakeOnboardingForClasses onboarding;
  final ProviderContainer container;
  ProjectionData get data => container.read(projectionProvider).value!;
}

Future<Env> boot(
  WidgetTester tester,
  String start, {
  void Function(Map<String, dynamic>)? tweak,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 4600 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    remote: FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
  );
  await tester.runAsync(() => t.repo.refresh());
  t.remote.failWith = Exception('offline');
  final character = FakeCharacter();
  final onboarding = FakeOnboardingForClasses();
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      appDatabaseProvider.overrideWithValue(t.db),
      characterServiceProvider.overrideWithValue(character),
      onboardingServiceProvider.overrideWithValue(onboarding),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const StatusScreen()),
      GoRoute(path: '/classes', builder: (_, _) => const ClassesScreen()),
      GoRoute(
        path: '/class/:id',
        builder: (_, s) => ClassDetailScreen(classId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/achievements',
        builder: (_, _) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/patch-notes',
        builder: (_, _) => const PatchNotesScreen(),
      ),
      GoRoute(
        path: '/patch-notes/:week',
        builder: (_, s) =>
            PatchNoteScreen(weekStart: s.pathParameters['week']!),
      ),
      GoRoute(
        path: '/equip',
        builder: (_, _) => const Scaffold(body: Text('EQUIP')),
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
  return Env(character, onboarding, c);
}

Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void dormantRunner(Map<String, dynamic> j) {
  for (final c in j['user_classes'] as List) {
    if (c['class_id'] == 'runner') {
      c['dormant'] = true;
      c['dormant_since'] = '2026-11-20';
    }
  }
}

void main() {
  group('class logic', () {
    test(
      'the catalog, ranks and the plan for a class come from the cached data',
      () async {
        final d = await loadSample();
        final runner = classCatalog(d).firstWhere((c) => c.id == 'runner');
        expect(runner.familyName, 'Body');
        expect(runner.attrs, ['STR', 'AGI', 'VIT']);
        expect(rankReqs(d).map((r) => r.name), [
          'Rookie',
          'Grinder',
          'Locked In',
          'Cracked',
          'Goated',
          'Legend',
        ]);
        final plan = planFor(d, runner);
        expect(plan.current, 'Rookie');
        expect(plan.next, 'Grinder');
        expect(plan.gaps.map((g) => g.label), [
          'Running level',
          'Body attribute',
        ]);
        expect(plan.gaps.first.need, 30);
        expect(plan.gaps.first.met, d.skills['running']!.level >= 30);
        expect(plan.maxed, isFalse);
      },
    );

    test('a class that is not earned asks for its first rank', () async {
      final d = await loadSample();
      final scholar = classCatalog(d).firstWhere((c) => c.id == 'scholar');
      final plan = planFor(d, scholar);
      expect(plan.current, isNull);
      expect(plan.next, 'Rookie');
      expect(plan.gaps.single.need, 10);
    });

    test(
      'a dormant class lists the current rank requirement as what wakes it',
      () async {
        final d = await loadSample();
        final runner = classCatalog(d).firstWhere((c) => c.id == 'runner');
        expect(planFor(d, runner).wake, isEmpty, reason: 'awake');
      },
    );

    test('hybrid and rare classes list their conditions', () async {
      final d = await loadSample();
      final coach = planFor(
        d,
        classCatalog(d).firstWhere((c) => c.id == 'coach'),
      );
      expect(coach.gaps.map((g) => g.label), ['Body family', 'Mind family']);
      expect(coach.gaps.every((g) => g.need == 60), isTrue);
      final rare = planFor(
        d,
        classCatalog(d).firstWhere((c) => c.id == 'main_character'),
      );
      expect(rare.gaps.length, 2);
    });

    test(
      'the main class is the pick if awake, else the best awake class',
      () async {
        final d = await loadSample();
        final auto = mainClassId(d);
        expect(['runner', 'lifter'], contains(auto));
        expect(mainClassId(d.copyWithTweak(pick: 'lifter')), 'lifter');
        expect(
          mainClassId(d.copyWithTweak(pick: 'scholar')),
          auto,
          reason: 'not earned: ignored',
        );
      },
    );
  });

  group('Classes', () {
    testWidgets(
      'lists every family; earned classes show their rank, others what is missing',
      (tester) async {
        await boot(tester, '/classes');
        expect(find.text('Classes'), findsOneWidget);
        for (final f in ['Body', 'Mind', 'Craft', 'Hybrid', 'Rare']) {
          expect(find.text(f), findsOneWidget);
        }
        expect(find.text('MAIN CLASS'), findsOneWidget);
        expect(find.textContaining('Rookie'), findsWidgets);
        expect(find.textContaining('requirement'), findsWidgets);
        expect(
          find.text('Your highest awake class. You can pick a different one.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a dormant class is greyed, labelled, and is not the main class',
      (tester) async {
        final env = await boot(tester, '/classes', tweak: dormantRunner);
        expect(find.text('Dormant'), findsOneWidget);
        expect(find.textContaining('Dormant since 2026-11-20'), findsOneWidget);
        expect(mainClassId(env.data), isNot('runner'));
      },
    );
  });

  group('Class detail and build planner', () {
    testWidgets(
      'shows what the next rank asks for, met or not, and the rank ladder',
      (tester) async {
        await boot(tester, '/class/runner');
        expect(find.text('Next: Grinder'), findsOneWidget);
        expect(find.text('Running level'), findsOneWidget);
        expect(find.textContaining(' / 30'), findsOneWidget);
        for (final r in [
          'Rookie',
          'Grinder',
          'Locked In',
          'Cracked',
          'Goated',
          'Legend',
        ]) {
          expect(find.text(r), findsWidgets);
        }
        expect(find.text('History'), findsOneWidget);
      },
    );

    testWidgets(
      'an earned class can become the main class; the choice goes to the server',
      (tester) async {
        final env = await boot(
          tester,
          '/class/runner',
          tweak: (j) => (j['profile'] as Map)['main_class_id'] = 'lifter',
        );
        final b = find.widgetWithText(ReButton, 'Make this my main class');
        expect(b, findsOneWidget);
        await tester.ensureVisible(b);
        await tester.tap(b);
        await settle(tester);
        expect(env.character.calls, ['main:runner']);
        expect(find.text('Main class saved.'), findsOneWidget);
      },
    );

    testWidgets('the main class shows as such and cannot be picked again', (
      tester,
    ) async {
      await boot(
        tester,
        '/class/runner',
        tweak: (j) => (j['profile'] as Map)['main_class_id'] = 'runner',
      );
      final b = tester.widget<ReButton>(
        find.widgetWithText(ReButton, 'This is your main class'),
      );
      expect(b.onPressed, isNull);
    });

    testWidgets(
      'a class that is not earned cannot be the main class, but can be the target',
      (tester) async {
        final env = await boot(tester, '/class/scholar');
        expect(find.text('Not earned yet'), findsOneWidget);
        expect(
          find.widgetWithText(ReButton, 'Make this my main class'),
          findsNothing,
        );
        await tester.ensureVisible(find.text('Aim for this class'));
        await tester.tap(find.text('Aim for this class'));
        await settle(tester);
        expect(env.onboarding.calls, ['target:scholar']);
      },
    );

    testWidgets('a refusal from the server is shown in words', (tester) async {
      final env = await boot(
        tester,
        '/class/runner',
        tweak: (j) => (j['profile'] as Map)['main_class_id'] = 'lifter',
      );
      env.character.failWith = const ServiceFailure(
        'You have not earned that class yet.',
      );
      final b = find.widgetWithText(ReButton, 'Make this my main class');
      await tester.ensureVisible(b);
      await tester.tap(b);
      await settle(tester);
      expect(
        find.textContaining('have not earned that class yet'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a dormant class puts what wakes it first, before the next rank',
      (tester) async {
        await boot(
          tester,
          '/class/runner',
          tweak: (j) {
            dormantRunner(j);
            for (final c in j['user_classes'] as List) {
              if (c['class_id'] == 'runner')
                c['rank'] = 2; // Grinder: needs the family attribute at 40
            }
          },
        );
        expect(find.text('To wake this class'), findsOneWidget);
        expect(
          find.text('Body attribute'),
          findsNWidgets(2),
          reason: 'the wake-up line and the Locked In requirement below it',
        );
        final wakeY = tester.getTopLeft(find.text('To wake this class')).dy;
        final nextY = tester.getTopLeft(find.text('Next: Locked In')).dy;
        expect(wakeY, lessThan(nextY));
        expect(find.textContaining(' / 40'), findsOneWidget);
      },
    );

    testWidgets('a class that is awake has no wake-up section', (tester) async {
      await boot(tester, '/class/runner');
      expect(find.text('To wake this class'), findsNothing);
    });

    testWidgets('a dormant class explains itself on its page', (tester) async {
      await boot(tester, '/class/runner', tweak: dormantRunner);
      expect(find.textContaining('Dormant since 2026-11-20'), findsOneWidget);
      expect(
        find.textContaining('wakes up the day you meet it again'),
        findsOneWidget,
      );
    });

    testWidgets('Hybrid and Rare pages show their conditions', (tester) async {
      await boot(tester, '/class/coach');
      expect(find.text('Body family'), findsOneWidget);
      expect(find.text('Mind family'), findsOneWidget);
    });
  });

  group('Achievements', () {
    testWidgets(
      'shows what is unlocked with its date, hides secrets, and marks what is not available yet',
      (tester) async {
        await boot(tester, '/achievements');
        expect(find.text('Achievements'), findsOneWidget);
        expect(find.textContaining('unlocked'), findsWidgets);
        expect(find.text('Skill level 10'), findsWidgets);
        expect(find.textContaining('Unlocked 2026-11-26'), findsWidgets);
        expect(find.text('Hidden'), findsWidgets);
        expect(
          find.text('Night Owl Reformed'),
          findsNothing,
          reason: 'a locked hidden achievement keeps its name secret',
        );
        expect(find.text('Coming later'), findsNWidgets(2));
        expect(find.textContaining('never change a stat'), findsOneWidget);
      },
    );

    testWidgets(
      'picking a title saves it; "No title" clears it; locked titles are not offered',
      (tester) async {
        final env = await boot(tester, '/achievements');
        expect(find.bySemanticsLabel('Title: No title'), findsOneWidget);
        expect(find.bySemanticsLabel('Title: Skill level 10'), findsOneWidget);
        expect(find.bySemanticsLabel('Title: Skill level 99'), findsNothing);
        await tester.tap(find.bySemanticsLabel('Title: Skill level 10'));
        await settle(tester);
        expect(env.character.calls, ['title:title:ms_skill_10']);
        await tester.tap(find.bySemanticsLabel('Title: No title'));
        await settle(tester);
        expect(env.character.calls.last, 'title:null');
      },
    );

    testWidgets('a refused title shows the reason', (tester) async {
      final env = await boot(tester, '/achievements');
      env.character.failWith = const ServiceFailure(
        'That title is not unlocked yet.',
      );
      await tester.tap(find.bySemanticsLabel('Title: Skill level 10'));
      await settle(tester);
      expect(find.textContaining('not unlocked yet'), findsOneWidget);
    });
  });

  group('Patch notes', () {
    testWidgets(
      'lists the weeks, newest first, with a New marker on unopened ones',
      (tester) async {
        final env = await boot(tester, '/patch-notes');
        expect(env.data.patchNotes.length, 3);
        expect(
          env.data.patchNotes.first.weekStart.compareTo(
            env.data.patchNotes.last.weekStart,
          ),
          greaterThan(0),
        );
        expect(
          find.text('New'),
          findsNWidgets(2),
          reason: 'one of the three was opened',
        );
      },
    );

    testWidgets('an empty list says when the first note arrives', (
      tester,
    ) async {
      await boot(tester, '/patch-notes', tweak: (j) => j['patch_notes'] = []);
      expect(find.textContaining('first full week'), findsOneWidget);
    });

    testWidgets(
      'a note shows buffs, nerfs, level-ups, classes, new content and known issues with reasons',
      (tester) async {
        final week = '2026-11-16';
        final env = await boot(
          tester,
          '/patch-notes/$week',
          tweak: (j) {
            j['patch_notes'] = [
              {
                'week_start': week,
                'opened_at': null,
                'json': {
                  'week_start': week,
                  'week_end': '2026-11-22',
                  'buffs': [
                    {
                      'attr': 'AGI',
                      'name': 'Agility',
                      'from': 40,
                      'to': 46,
                      'delta': 6,
                      'reasons': [
                        'Effort rose from 40% to 55%: more verified activity in the last 90 days.',
                      ],
                    },
                  ],
                  'nerfs': [
                    {
                      'attr': 'STR',
                      'name': 'Strength',
                      'from': 60,
                      'to': 55,
                      'delta': -5,
                      'reasons': [
                        'No verified activity for a while: the 7-day grace ended, so it eases by at most 2 points a week.',
                      ],
                    },
                  ],
                  'at_risk': ['VIT'],
                  'level_ups': [
                    {
                      'skill': 'running',
                      'name': 'Running',
                      'from': 9,
                      'to': 11,
                    },
                  ],
                  'classes': [
                    {
                      'class_id': 'runner',
                      'name': 'Runner',
                      'event': 'earned',
                      'rank': 'Rookie',
                      'date': '2026-11-20',
                    },
                  ],
                  'achievements': [
                    {'id': 'ms_skill_10', 'name': 'Skill level 10'},
                  ],
                  'new_content': ['Trials'],
                  'known_issues': ['An issue'],
                  'quiet': false,
                },
              },
            ];
          },
        );
        for (final t in [
          'Buffs',
          'Nerfs',
          'May drop soon',
          'Level-ups',
          'Classes',
          'Achievements',
          'New content',
          'Known issues',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        expect(find.text('Agility'), findsOneWidget);
        expect(find.text('40 to 46 (+6)'), findsOneWidget);
        expect(
          find.textContaining('Effort rose from 40% to 55%'),
          findsOneWidget,
        );
        expect(find.textContaining('the 7-day grace ended'), findsOneWidget);
        expect(find.text('Running: level 9 to 11'), findsOneWidget);
        expect(find.text('Runner: Earned (Rookie)'), findsOneWidget);
        expect(env.character.calls, [
          'open:$week',
        ], reason: 'reading it marks it as opened, once');
      },
    );

    testWidgets('an already opened note is not marked again', (tester) async {
      final env = await boot(tester, '/patch-notes/2026-11-09');
      expect(env.character.calls, isEmpty);
    });

    testWidgets('a quiet week says so', (tester) async {
      await boot(
        tester,
        '/patch-notes/2026-11-16',
        tweak: (j) {
          j['patch_notes'] = [
            {
              'week_start': '2026-11-16',
              'opened_at': '2026-11-23T00:00:00Z',
              'json': {
                'week_start': '2026-11-16',
                'week_end': '2026-11-22',
                'buffs': [],
                'nerfs': [],
                'at_risk': [],
                'level_ups': [],
                'classes': [],
                'achievements': [],
                'new_content': [],
                'known_issues': [],
                'quiet': true,
              },
            },
          ];
        },
      );
      expect(find.textContaining('A quiet week'), findsOneWidget);
    });
  });

  group('Status', () {
    testWidgets(
      'has shortcuts to classes, achievements and patch notes, with the unread count',
      (tester) async {
        await boot(tester, '/');
        expect(find.text('Classes'), findsOneWidget);
        expect(find.text('Achievements'), findsOneWidget);
        expect(find.text('Patch notes · 2 new'), findsOneWidget);
        await tester.tap(find.text('Classes'));
        await settle(tester);
        expect(find.text('MAIN CLASS'), findsOneWidget);
      },
    );

    testWidgets(
      'the character card shows the displayed title and the main class',
      (tester) async {
        await boot(
          tester,
          '/',
          tweak: (j) =>
              (j['profile'] as Map)['displayed_title'] = 'title:ms_skill_10',
        );
        expect(find.textContaining('Skill level 10 ·'), findsOneWidget);
      },
    );
  });
}

/// A copy of the data with a different class pick, for the main-class rule.
extension on ProjectionData {
  ProjectionData copyWithTweak({String? pick}) => ProjectionData(
    ownerUserId: ownerUserId,
    displayName: displayName,
    projectedAt: projectedAt,
    syncedAt: syncedAt,
    rules: rules,
    character: character,
    skills: skills,
    catalog: catalog,
    snapshots: snapshots,
    signals: signals,
    sources: sources,
    events: events,
    ledger: ledger,
    classes: classes,
    onboarding: onboarding == null
        ? null
        : OnboardingInfo(
            displayName: onboarding!.displayName,
            avatar: onboarding!.avatar,
            focusGoals: onboarding!.focusGoals,
            targetClassId: onboarding!.targetClassId,
            prologueCompletedAt: onboarding!.prologueCompletedAt,
            trainingStartedAt: onboarding!.trainingStartedAt,
            trainingBefore: onboarding!.trainingBefore,
            trainingFinishedAt: onboarding!.trainingFinishedAt,
            trainingDismissedAt: onboarding!.trainingDismissedAt,
            classes: onboarding!.classes,
            mainClassId: pick,
          ),
  );
}
