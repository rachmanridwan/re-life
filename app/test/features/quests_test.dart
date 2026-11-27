import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/cache/quests_service.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/quests/new_habit_screen.dart';
import 'package:relife/features/quests/quests_screen.dart';

import '../support/fonts.dart';
import '../support/projection_fixture.dart';

class FakeQuests implements QuestsService {
  final calls = <String>[];
  Object? failWith;
  Map<String, dynamic>? lastRule;
  Map<String, dynamic>? lastTodo;

  Future<void> _do(String s) async {
    calls.add(s);
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> createHabit({
    required String name,
    required Map<String, dynamic>? rule,
    required List<int> weekdays,
  }) {
    lastRule = rule;
    return _do('createHabit:$name:${weekdays.join()}:${rule?['type']}');
  }

  @override
  Future<void> archiveHabit(String id) => _do('archive:$id');
  @override
  Future<void> setManualCheck({
    required String habitId,
    required String date,
    required bool passed,
  }) => _do('manual:$date:$passed');
  @override
  Future<void> createTodo({
    required String title,
    required String category,
    required String size,
    required String kind,
    String? skillId,
    Map<String, dynamic>? linkRule,
  }) {
    lastTodo = {
      'title': title,
      'category': category,
      'size': size,
      'kind': kind,
      'skill': skillId,
      'link': linkRule,
    };
    return _do('createTodo:$title');
  }

  @override
  Future<void> setTodoDone(String id, bool done) => _do('done:$id:$done');
  @override
  Future<void> deleteTodo(String id) => _do('delete:$id');
  @override
  Future<void> refreshProjection() async => calls.add('refresh');
}

final fixtureNow = DateTime(2026, 11, 26, 12);

Finder checkbox(String title) =>
    find.byWidgetPredicate((w) => w is ReCheckbox && w.label == 'Done: $title');

Future<({ProviderContainer c, FakeQuests quests, ProjectionData data})> boot(
  WidgetTester tester, {
  String start = '/quests',
  double height = 844,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(390 * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
  );
  final data = (await tester.runAsync(() => t.repo.refresh()))!;
  t.remote.failWith = Exception('offline');
  final quests = FakeQuests();
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      questsServiceProvider.overrideWithValue(quests),
      appDatabaseProvider.overrideWithValue(t.db),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/quests',
        builder: (_, _) => QuestsScreen(now: fixtureNow),
      ),
      GoRoute(path: '/habit/new', builder: (_, _) => const NewHabitScreen()),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(theme: buildReTheme(), routerConfig: router),
    ),
  );
  await settle(tester);
  return (c: c, quests: quests, data: data);
}

Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  group('cache', () {
    test(
      'habits, checks, quests and to-dos round-trip through the on-device cache',
      () async {
        final t = newRepo();
        final d = await t.repo.refresh();
        expect(d.habits.map((h) => h.verified), [true, false]);
        expect(d.habits.first.rule!['type'], 'sleep_before');
        expect(d.habits.first.weekdays, [1, 2, 3, 4, 5, 6, 7]);
        expect(d.habitChecks.where((c) => c.source == 'manual'), isNotEmpty);
        expect(d.quests.where((q) => q.scope == 'daily').length, 3);
        expect(d.quests.where((q) => q.scope == 'weekly').length, 2);
        expect(
          d.todos.where((t) => t.kind == 'linked').single.linkRule!['kind'],
          'pr_merged',
        );
        expect(d.todos.where((t) => t.done).single.isPlain, isTrue);
      },
    );
  });

  group('Quests tab', () {
    testWidgets(
      'daily and weekly quests with progress, offline from the cache',
      (tester) async {
        final env = await boot(tester);
        expect(find.text('Quests'), findsWidgets);
        expect(find.textContaining('Daily · resets in'), findsOneWidget);
        expect(find.textContaining('Weekly · ends'), findsOneWidget);
        for (final q in env.data.quests) {
          expect(find.text(q.title), findsOneWidget, reason: q.title);
        }
        expect(find.text('0 / 3 done'), findsOneWidget);
        expect(
          find.textContaining('Quests complete themselves'),
          findsOneWidget,
        );
        expect(
          find.textContaining('never stats'),
          findsOneWidget,
          reason: 'quests grant Rested XP, not stats',
        );
        expect(
          find.textContaining('+XP'),
          findsNothing,
          reason: 'no XP reward is shown for quests',
        );
      },
    );

    testWidgets('quest cards show real progress numbers', (tester) async {
      final env = await boot(tester);
      final weekly = env.data.quests.firstWhere(
        (q) => q.type == 'active_minutes',
      );
      expect(
        find.textContaining(
          '${weekly.progress.round()} / ${weekly.target.round()} min',
        ),
        findsOneWidget,
      );
    });
  });

  group('Habits tab', () {
    testWidgets(
      'verified habits are badged and read-only; manual habits toggle by tap',
      (tester) async {
        final env = await boot(tester);
        await tester.tap(find.text('Habits'));
        await settle(tester, rounds: 3);
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('Manual'), findsOneWidget);
        expect(find.textContaining('Verified habits feed WIL'), findsOneWidget);
        expect(find.textContaining('Self-logged · streak'), findsOneWidget);
        expect(find.textContaining('no WIL'), findsOneWidget);

        // tapping a verified habit's day does nothing; tapping a manual one calls the service
        final verifiedDay = find
            .bySemanticsLabel(
              RegExp(r'^Sleep before 23:00, 26 Nov: (done|not done)$'),
            )
            .first;
        await tester.tap(verifiedDay);
        await settle(tester, rounds: 2);
        expect(env.quests.calls.where((c) => c.startsWith('manual')), isEmpty);

        final cell = find
            .bySemanticsLabel(RegExp(r'^Journal, 26 Nov: (done|not done)$'))
            .first;
        await tester.tap(cell);
        await settle(tester, rounds: 3);
        expect(
          env.quests.calls.any((c) => c.startsWith('manual:2026-11-26')),
          isTrue,
        );
        expect(
          env.quests.calls,
          contains('refresh'),
          reason: 'the projection refreshes right after a change',
        );
      },
    );

    testWidgets('New habit opens the creation screen', (tester) async {
      await boot(tester);
      await tester.tap(find.text('Habits'));
      await settle(tester, rounds: 3);
      await tester.tap(find.text('New habit'));
      await settle(tester, rounds: 3);
      expect(find.text('How should we check it?'), findsOneWidget);
    });
  });

  group('To-do tab', () {
    Future<void> openTodo(WidgetTester tester) async {
      await tester.tap(find.text('To-do'));
      await settle(tester, rounds: 3);
    }

    testWidgets('task XP bar, plain and linked rows, done list', (
      tester,
    ) async {
      final env = await boot(tester);
      await openTodo(tester);
      expect(find.text('Task XP today'), findsOneWidget);
      expect(find.text('Renew passport photo'), findsOneWidget);
      expect(find.text('Ship login feature'), findsOneWidget);
      expect(
        find.textContaining('Linked · closes on a merged PR'),
        findsOneWidget,
      );
      expect(
        find.textContaining('+10 task XP'),
        findsOneWidget,
        reason: 'size S = 10 from the rules',
      );
      expect(
        find.text('Call landlord'),
        findsOneWidget,
        reason: 'in the done list',
      );
      expect(find.textContaining('never change your stats'), findsOneWidget);
      final linked = env.data.todos.firstWhere((t) => t.kind == 'linked');
      expect(
        find.bySemanticsLabel('Done: ${linked.title}'),
        findsNothing,
        reason: 'a linked task has no checkbox',
      );
    });

    testWidgets('ticking a plain to-do calls the service and refreshes', (
      tester,
    ) async {
      final env = await boot(tester);
      await openTodo(tester);
      final plain = env.data.todos.firstWhere((t) => t.isPlain && !t.done);
      await tester.tap(checkbox(plain.title));
      await settle(tester, rounds: 3);
      expect(env.quests.calls, contains('done:${plain.id}:true'));
      expect(env.quests.calls, contains('refresh'));
    });

    testWidgets('a refused change is explained, not swallowed', (tester) async {
      final env = await boot(tester);
      await openTodo(tester);
      env.quests.failWith = const ServiceFailure(
        'That to-do can no longer be changed.',
      );
      final plain = env.data.todos.firstWhere((t) => t.isPlain && !t.done);
      await tester.tap(checkbox(plain.title));
      await settle(tester, rounds: 3);
      expect(find.text('That to-do can no longer be changed.'), findsOneWidget);
    });

    testWidgets('add a plain to-do and a linked one', (tester) async {
      final env = await boot(tester, height: 1400);
      await openTodo(tester);
      await tester.tap(find.text('Add to-do'));
      await settle(tester, rounds: 3);
      await tester.pump(const Duration(seconds: 1));
      final add = find.widgetWithText(ReButton, 'Add to-do');
      expect(
        tester.widget<ReButton>(add).onPressed,
        isNull,
        reason: 'a title is required',
      );
      await tester.enterText(find.byType(TextField).last, 'Pay rent');
      await tester.tap(find.text('Money'));
      await tester.tap(find.text('L · 50 XP'));
      await tester.pump();
      await tester.tap(add);
      await settle(tester, rounds: 3);
      expect(env.quests.lastTodo, {
        'title': 'Pay rent',
        'category': 'money',
        'size': 'L',
        'kind': 'plain',
        'skill': null,
        'link': null,
      });

      await tester.pump(
        const Duration(seconds: 1),
      ); // let the first sheet close
      await tester.tap(find.text('Add to-do'));
      await settle(tester, rounds: 3);
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField).last, 'Ship search');
      await tester.tap(find.text('Build'));
      await tester.tap(find.text('It closes itself'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ReButton, 'Add to-do'));
      await settle(tester, rounds: 3);
      expect(env.quests.lastTodo!['kind'], 'linked');
      expect(env.quests.lastTodo!['link'], {'kind': 'pr_merged'});
      expect(
        env.quests.lastTodo!['skill'],
        'programming',
        reason: 'the first skill of the category',
      );
    });
  });

  group('New habit', () {
    testWidgets('offers only checks iOS can verify and sends the chosen rule', (
      tester,
    ) async {
      final env = await boot(tester, start: '/habit/new', height: 1500);
      expect(find.textContaining('Sleep data'), findsWidgets);
      expect(find.textContaining('Steps'), findsWidgets);
      expect(
        find.textContaining('App usage'),
        findsNothing,
        reason: 'screen time is Android-only',
      );
      expect(
        find.textContaining('WakaTime'),
        findsNothing,
        reason: 'shown only once connected',
      );
      expect(find.textContaining('Coding'), findsNothing);
      expect(find.textContaining('Verified: checks itself'), findsOneWidget);

      await tester.tap(find.text('23:30'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ReButton, 'Save habit'));
      await settle(tester, rounds: 3);
      expect(env.quests.lastRule, {'type': 'sleep_before', 'time': '23:30'});
      expect(
        env.quests.calls.firstWhere((c) => c.startsWith('createHabit')),
        startsWith('createHabit:Sleep before 23:30:1234567'),
      );
    });

    testWidgets('a manual habit sends no rule and says it never affects WIL', (
      tester,
    ) async {
      final env = await boot(tester, start: '/habit/new', height: 1500);
      await tester.tap(find.textContaining("I'll check it myself"));
      await tester.pump();
      expect(find.textContaining('never affect WIL'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Journal');
      await tester.pump();
      await tester.tap(find.widgetWithText(ReButton, 'Save habit'));
      await settle(tester, rounds: 3);
      expect(env.quests.lastRule, isNull);
    });

    testWidgets('weekdays can be toggled but at least one stays selected', (
      tester,
    ) async {
      final env = await boot(tester, start: '/habit/new', height: 1500);
      await tester.tap(find.bySemanticsLabel('Saturday'));
      await tester.tap(find.bySemanticsLabel('Sunday'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ReButton, 'Save habit'));
      await settle(tester, rounds: 3);
      expect(
        env.quests.calls.firstWhere((c) => c.startsWith('createHabit')),
        contains(':12345:'),
      );
    });
  });
}
