import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/cache/level_up.dart';
import 'package:relife/core/cache/projection_remote.dart';
import 'package:relife/core/format.dart';

import '../support/projection_fixture.dart';

void main() {
  test(
    'refresh stores the projection and read() returns it from disk only',
    () async {
      final t = newRepo();
      expect(
        await t.repo.read(),
        isNull,
        reason: 'nothing before the first sync',
      );
      await t.repo.refresh();
      final fetchesAfterRefresh = t.remote.fetches;

      final d = (await t.repo.read(userId: 'u-sample'))!;
      expect(
        t.remote.fetches,
        fetchesAfterRefresh,
        reason: 'reading the cache never touches the network',
      );
      expect(d.character!.level, greaterThan(1));
      expect(d.skills.keys, contains('running'));
      expect(d.catalog['running']!.name, 'Running');
      expect(d.rules['version'], 1);
      expect(d.latest('AGI')!.parts, isNotEmpty);
      expect(d.projectedAt, DateTime.utc(2026, 11, 26, 9));
    },
  );

  test(
    'first paint reads only the cache and takes far less than a second (acceptance: < 1 s)',
    () async {
      final t = newRepo();
      await t.repo.refresh();
      final sw = Stopwatch()..start();
      final d = await t.repo.read(userId: 'u-sample');
      sw.stop();
      // ignore: avoid_print
      print(
        'cache read of ${d!.events.length} events, ${d.ledger.length} ledger rows, ${d.snapshots.length} snapshots: ${sw.elapsedMilliseconds} ms',
      );
      expect(sw.elapsedMilliseconds, lessThan(1000));
    },
  );

  test('a failed refresh keeps the previous cache untouched', () async {
    final t = newRepo();
    await t.repo.refresh();
    final before = (await t.repo.read())!;

    t.remote.failWith = Exception('offline');
    await expectLater(t.repo.refresh(), throwsException);
    final after = (await t.repo.read())!;
    expect(after.character!.totalXp, before.character!.totalXp);
    expect(after.events.length, before.events.length);
    expect(after.snapshots.length, before.snapshots.length);
  });

  test(
    'the cache is swapped in one transaction: a write that fails midway leaves the old projection',
    () async {
      final t = newRepo();
      await t.repo.refresh();
      final good = (await t.repo.read())!;

      // A row that violates the schema (null NOT NULL) fails after earlier tables were already rewritten.
      t.remote.serve(
        () => sampleRemote(
          tweak: (j) => (j['events'] as List).last['kind'] = null,
        ),
      );
      await expectLater(t.repo.refresh(), throwsA(anything));
      final after = (await t.repo.read())!;
      expect(after.events.length, good.events.length);
      expect(after.character!.totalXp, good.character!.totalXp);
      expect(
        after.syncedAt,
        good.syncedAt,
        reason: 'the sync stamp did not move either',
      );
    },
  );

  test(
    'a different signed-in user never sees the previous user\'s data',
    () async {
      final t = newRepo();
      await t.repo.refresh();
      expect(await t.repo.read(userId: 'someone-else'), isNull);

      t.remote.serve(
        () => sampleRemote(
          userId: 'u2',
          tweak: (j) {
            j['character'] = null;
            j['user_skills'] = [];
            j['attribute_snapshots'] = [];
            j['events'] = [];
            j['xp_ledger'] = [];
          },
        ),
      );
      await t.repo.refresh();
      final d = (await t.repo.read(userId: 'u2'))!;
      expect(d.events, isEmpty);
      expect(d.skills, isEmpty);
      expect(d.isEmpty, isTrue);
    },
  );

  test(
    'wipeUserData clears the cache and the per-user sync cursor (sign-out)',
    () async {
      final t = newRepo();
      await t.repo.refresh();
      await t.db.setMeta(
        'healthkit.synced_to:u-sample',
        '2026-11-26T00:00:00Z',
      );
      await t.db.wipeUserData();
      expect(await t.repo.read(), isNull);
      expect(await t.db.getMeta('healthkit.synced_to:u-sample'), isNull);
    },
  );

  group('level-up', () {
    RemoteProjection Function() withLevel(int level, {int lifting = 10}) =>
        () => sampleRemote(
          tweak: (j) {
            (j['character'] as Map)['level'] = level;
            for (final s in (j['user_skills'] as List)) {
              if (s['skill_id'] == 'strength') s['level'] = lifting;
            }
          },
        );

    test('never on the very first sync', () async {
      final t = newRepo(remote: FakeProjectionRemote(withLevel(30)));
      await t.repo.refresh();
      expect(await t.repo.pendingLevelUp(), isNull);
    });

    test(
      'shown when the level goes up, with the gains, and only once',
      () async {
        final t = newRepo(
          remote: FakeProjectionRemote(withLevel(30, lifting: 10)),
        );
        await t.repo.refresh();
        t.remote.serve(
          () => sampleRemote(
            tweak: (j) {
              (j['character'] as Map)['level'] = 31;
              for (final s in (j['user_skills'] as List)) {
                if (s['skill_id'] == 'strength') s['level'] = 13;
              }
              for (final s in (j['attribute_snapshots'] as List).where(
                (s) => s['attr'] == 'STR' && s['date'] == '2026-11-26',
              )) {
                s['shown'] = (s['shown'] as num) + 4.0;
              }
            },
          ),
        );
        await t.repo.refresh();

        final up = (await t.repo.pendingLevelUp())!;
        expect((up.from, up.to), (30, 31));
        expect(up.gains.map((g) => g.id), containsAll(['STR', 'strength']));
        final str = up.gains.firstWhere((g) => g.id == 'STR');
        final before =
            (sampleRemote().snapshots.firstWhere(
                      (s) => s['attr'] == 'STR' && s['date'] == '2026-11-26',
                    )['shown']
                    as num)
                .toDouble();
        expect(
          (str.from, str.to),
          ('${displayAttr(before)}', '${displayAttr(before + 4)}'),
          reason: 'the same rounding rule as every other screen',
        );

        await t.repo.acknowledgeLevelUp();
        expect(await t.repo.pendingLevelUp(), isNull);
        await t.repo.refresh();
        expect(
          await t.repo.pendingLevelUp(),
          isNull,
          reason: 'same level again: no repeat',
        );
      },
    );

    test(
      'a rules change that lowers the level is never celebrated, and the next real gain is',
      () async {
        final t = newRepo(remote: FakeProjectionRemote(withLevel(30)));
        await t.repo.refresh();
        t.remote.serve(withLevel(28));
        await t.repo.refresh();
        expect(await t.repo.pendingLevelUp(), isNull);
        t.remote.serve(withLevel(29));
        await t.repo.refresh();
        expect(
          (await t.repo.pendingLevelUp())!.to,
          29,
          reason: 'back above the lowered level: a real gain',
        );
      },
    );
  });

  test(
    'server-provided level bounds drive the bars (no curve in the app)',
    () async {
      final d = await loadSample();
      final c = d.character!;
      expect(c.floorXp, lessThanOrEqualTo(c.totalXp));
      expect(c.nextXp!, greaterThan(c.totalXp));
      expect(c.progress, inInclusiveRange(0, 1));
      for (final s in d.skills.values) {
        expect(s.progress, inInclusiveRange(0, 1));
        expect(s.ghostProgress, greaterThanOrEqualTo(s.progress));
      }
    },
  );

  test(
    'detectLevelUp is silent without an acknowledged level or without a rise',
    () async {
      final d = await loadSample();
      expect(detectLevelUp(acknowledged: null, before: null, after: d), isNull);
      expect(
        detectLevelUp(acknowledged: d.character!.level, before: d, after: d),
        isNull,
      );
      expect(
        detectLevelUp(
          acknowledged: d.character!.level - 1,
          before: null,
          after: d,
        )!.gains,
        isEmpty,
        reason: 'no previous cache: still a level-up, just without gain rows',
      );
    },
  );
}
