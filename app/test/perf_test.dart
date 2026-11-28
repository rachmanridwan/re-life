import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/cache/projection_remote.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/status/status_screen.dart';

import 'support/fonts.dart';
import 'support/projection_fixture.dart';

// ROADMAP M10: "status window < 1 s from cache" (PRD §8). A heavy user's cache is built here (about 5,000
// events and ledger rows, more than the 90 days the app keeps for a person who wears a watch all day), and
// the time from launch to a drawn Status screen is measured. The limits are generous (CI machines are slow);
// they exist to catch a change that makes it an order of magnitude worse.

Map<String, dynamic> _row(Map<String, dynamic> r, int i, String idKey) => {
  ...r,
  idKey: '${r[idKey]}-$i',
};

RemoteProjection heavy({int copies = 12}) {
  final base = sampleRemote();
  final events = <Map<String, dynamic>>[];
  final ledger = <Map<String, dynamic>>[];
  for (var c = 0; c < copies; c++) {
    for (final e in base.events) {
      events.add(_row(e, c, 'id'));
    }
    for (final l in base.ledger) {
      ledger.add({
        ...l,
        'event_id': l['event_id'] == null ? null : '${l['event_id']}-$c',
      });
    }
  }
  return RemoteProjection(
    userId: base.userId,
    displayName: base.displayName,
    projectedAt: base.projectedAt,
    rulesVersion: base.rulesVersion,
    rules: base.rules,
    character: base.character,
    catalog: base.catalog,
    userSkills: base.userSkills,
    snapshots: base.snapshots,
    signals: base.signals,
    sources: base.sources,
    events: events,
    ledger: ledger,
    habits: base.habits,
    habitChecks: base.habitChecks,
    quests: base.quests,
    todos: base.todos,
    profile: base.profile,
    state: base.state,
    trainingProgress: base.trainingProgress,
    cosmetics: base.cosmetics,
    classes: base.classes,
    userClasses: base.userClasses,
    achievements: base.achievements,
    patchNotes: base.patchNotes,
    achievementCatalog: base.achievementCatalog,
  );
}

void main() {
  test('a heavy cache is written and read back fast', () async {
    final remote = FakeProjectionRemote(heavy);
    final t = newRepo(remote: remote);
    final big = heavy();
    expect(big.events.length, greaterThan(3000));

    final w = Stopwatch()..start();
    await t.repo.refresh();
    final write = w.elapsedMilliseconds;
    w
      ..reset()
      ..start();
    final data = await t.repo.read();
    final read = w.elapsedMilliseconds;
    // ignore: avoid_print
    print('PERF write=${write}ms read=${read}ms events=${data!.events.length}');
    expect(data.events.length, greaterThan(3000));
    expect(read, lessThan(800), reason: 'reading the whole cache on launch');
    expect(
      write,
      lessThan(5000),
      reason: 'a full refresh is written in one transaction',
    );
  });

  testWidgets(
    'the Status screen is drawn within a second of launch from the cache',
    (tester) async {
      await loadAppFonts();
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final t = newRepo(
        now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
        remote: FakeProjectionRemote(heavy),
      );
      await tester.runAsync(() => t.repo.refresh());
      t.remote.failWith = Exception('offline: only the cache');
      final c = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u-sample'),
          projectionRepositoryProvider.overrideWithValue(t.repo),
          appDatabaseProvider.overrideWithValue(t.db),
        ],
      );
      addTearDown(c.dispose);
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const StatusScreen())],
      );

      final sw = Stopwatch()..start();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp.router(
            theme: buildReTheme(),
            routerConfig: router,
          ),
        ),
      );
      var shown = false;
      for (var i = 0; i < 40 && !shown; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 16));
        shown = find.textContaining('Level').evaluate().isNotEmpty;
      }
      final ms = sw.elapsedMilliseconds;
      // ignore: avoid_print
      print('PERF status=${ms}ms');
      expect(shown, isTrue, reason: 'the character card is on screen');
      expect(
        ms,
        lessThan(1000),
        reason:
            'PRD §8: the status window renders from the local cache in under a second',
      );
    },
  );
}
