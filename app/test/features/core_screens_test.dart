import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/level_up.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/cache/proof_service.dart';
import 'package:relife/core/format.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/core/skills_ui.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/breakdown/breakdown_screen.dart';
import 'package:relife/features/level_up/level_up_dialog.dart';
import 'package:relife/features/log/log_screen.dart';
import 'package:relife/features/skill/skill_detail_screen.dart';
import 'package:relife/features/status/status_screen.dart';

import '../support/fonts.dart';
import '../support/projection_fixture.dart';

class FakeProof implements ProofService {
  final calls = <(String, String)>[];
  ProofFailure? failure;
  @override
  Future<void> attach({required String eventId, required String url}) async {
    calls.add((eventId, url));
    if (failure != null) throw failure!;
  }
}

typedef Env = ({
  ProviderContainer container,
  FakeProjectionRemote remote,
  FakeProof proof,
  ProjectionData? cached,
});

/// Seeds the on-device cache (as a previous session would have), then makes the network fail.
Future<Env> boot(
  WidgetTester tester, {
  bool seed = true,
  void Function(Map<String, dynamic>)? tweak,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    remote: tweak == null
        ? null
        : FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
  ); // a stale cache, as after a long offline spell
  final proof = FakeProof();
  ProjectionData? cached;
  if (seed) cached = await tester.runAsync(() => t.repo.refresh());
  t.remote.failWith = Exception('offline');
  final container = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      proofServiceProvider.overrideWithValue(proof),
      appDatabaseProvider.overrideWithValue(t.db),
    ],
  );
  addTearDown(() async {
    container.dispose();
  });
  return (container: container, remote: t.remote, proof: proof, cached: cached);
}

Future<void> pumpRouter(
  WidgetTester tester,
  ProviderContainer c, {
  String start = '/',
}) async {
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const StatusScreen()),
      GoRoute(
        path: '/attribute/:code',
        builder: (_, s) => BreakdownScreen(code: s.pathParameters['code']!),
      ),
      GoRoute(
        path: '/skill/:id',
        builder: (_, s) => SkillDetailScreen(skillId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/log',
        builder: (_, s) => LogScreen(
          skills: s.uri.queryParameters['skills']?.split(',').toSet(),
        ),
      ),
      GoRoute(
        path: '/equip',
        builder: (_, _) => const Scaffold(body: Text('EQUIP')),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const Scaffold(body: Text('SETTINGS')),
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
}

/// Lets drift (real async) and the widget tree catch up.
Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String tileText(WidgetTester tester, String code) {
  final tile = find.bySemanticsLabel(RegExp('^$code '));
  return tester.getSemantics(tile.first).label;
}

void main() {
  group('Status', () {
    testWidgets(
      'paints from the on-device cache with the network down, and says it is offline',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container);

        expect(
          env.remote.fetches,
          greaterThan(1),
          reason: 'a background refresh was attempted',
        );
        final d = env.cached!;
        expect(find.text('Rachman'), findsOneWidget);
        expect(find.text('LV'), findsOneWidget);
        expect(find.text('${d.character!.level}'), findsWidgets);
        expect(
          find.textContaining('Offline. Showing saved data'),
          findsOneWidget,
        );
        expect(find.text('Attributes'), findsOneWidget);
        expect(find.text('Skills'), findsOneWidget);
        expect(find.text('Gear'), findsOneWidget);
        expect(find.text('Apple Health'), findsOneWidget);
        // the XP line uses the server-provided bounds
        expect(
          find.textContaining('/ ${formatInt(d.character!.nextXp!)} XP'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'attribute tiles show exactly the cached numbers, rounded by the one rule',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container);
        for (final code in attrOrder) {
          final shown = displayAttr(env.cached!.latest(code)!.shown);
          expect(
            tileText(tester, code),
            startsWith('$code $shown,'),
            reason: code,
          );
        }
      },
    );

    testWidgets(
      'tapping a tile opens its breakdown; tapping a skill opens skill detail',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container);
        final tile = find.bySemanticsLabel(RegExp('^AGI ')).first;
        await tester.ensureVisible(tile);
        await settle(tester, rounds: 2);
        await tester.tap(tile);
        await settle(tester);
        expect(find.text('Agility'), findsOneWidget);
        expect(find.text('MEASURED'), findsOneWidget);
      },
    );

    testWidgets(
      'first launch, offline, nothing cached: an error panel with Try again, never a blank screen',
      (tester) async {
        final env = await boot(tester, seed: false);
        await pumpRouter(tester, env.container);
        expect(find.text('Could not load your status'), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      },
    );

    testWidgets(
      'a user with a projection but no verified activity sees the empty state with a way forward',
      (tester) async {
        final t = newRepo(
          now: DateTime.now().toUtc(),
          remote: FakeProjectionRemote(
            () => sampleRemote(
              tweak: (j) {
                j['character'] = null;
                j['user_skills'] = [];
                j['attribute_snapshots'] = [];
              },
            ),
          ),
        );
        await tester.runAsync(() => t.repo.refresh());
        t.remote.failWith = Exception('offline');
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final c = ProviderContainer(
          overrides: [
            currentUserIdProvider.overrideWithValue('u-sample'),
            projectionRepositoryProvider.overrideWithValue(t.repo),
          ],
        );
        addTearDown(c.dispose);
        await pumpRouter(tester, c);
        expect(find.text('No verified activity yet'), findsOneWidget);
        expect(find.text('Connect Apple Health'), findsOneWidget);
      },
    );
  });

  group('Breakdown (every number traceable)', () {
    testWidgets(
      'AGI: parts, sum line, rated capability signal and events that resolve to cached rows',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container, start: '/attribute/AGI');
        final d = env.cached!;
        final s = d.latest('AGI')!;

        expect(find.text('${displayAttr(s.shown)}'), findsWidgets);
        expect(find.text('/ 99'), findsOneWidget);
        for (final p in s.parts) {
          expect(
            find.textContaining('${p.label} · ${(p.weight * 100).round()}%'),
            findsOneWidget,
          );
        }
        // the arithmetic line reproduces raw from the parts shown
        final sum =
            s.parts.fold<double>(0, (a, p) => a + p.weight * p.value) +
            s.adjustments.fold<double>(0, (a, x) => a + x.delta);
        expect(sum, closeTo(s.raw, 1e-9));
        expect(
          find.textContaining('= ${s.raw.toStringAsFixed(1)}'),
          findsOneWidget,
        );

        // capability signal listed with its percentile
        expect(find.text('VO₂ max'), findsOneWidget);
        expect(find.textContaining('55th percentile'), findsOneWidget);

        // every listed event id exists in the cache (so the row can be rendered) and the shares add up
        for (final c in s.contributing) {
          for (final e in c.events) {
            expect(
              d.event(e.id),
              isNotNull,
              reason:
                  'event ${e.id} listed on the Breakdown must be in the cache',
            );
          }
        }
        final total = s.contributing.fold<double>(0, (a, c) => a + c.e90);
        expect(total, closeTo(s.e90!, 1e-6));
        expect(find.text('Where the XP came from'), findsOneWidget);
        expect(find.text('See all in the log'), findsOneWidget);
      },
    );

    testWidgets(
      'shown differs from raw: the screen explains why instead of showing a made-up number',
      (tester) async {
        final env = await boot(tester);
        // The sample is inside its grace period: pick an attribute whose shown value visibly differs from raw.
        final code = attrOrder.firstWhere((a) {
          final s = env.cached!.latest(a)!;
          return s.kind == 'held_grace' && (s.shown - s.raw).abs() >= 0.5;
        });
        await pumpRouter(tester, env.container, start: '/attribute/$code');
        final s = env.cached!.latest(code)!;
        expect(
          find.textContaining(
            'Today\'s raw reading is ${s.raw.toStringAsFixed(1)}',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('grace period'), findsOneWidget);
      },
    );

    testWidgets('no data on the device: a clear message, not a crash', (
      tester,
    ) async {
      final env = await boot(tester, seed: false);
      await pumpRouter(tester, env.container, start: '/attribute/AGI');
      expect(find.text('No data on this device'), findsOneWidget);
    });
  });

  group('Skill detail', () {
    testWidgets(
      'level, XP left, attribute split, 14-day chart, sources and milestones',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container, start: '/skill/running');
        final s = env.cached!.skills['running']!;
        expect(find.text('Running'), findsWidgets);
        expect(find.text('${s.level}'), findsWidgets);
        expect(find.text('${formatInt(s.xpLeft!)} XP left'), findsOneWidget);
        expect(find.text('To Lv ${s.level + 1}'), findsOneWidget);
        expect(find.text('Lifetime · never decays'), findsOneWidget);
        expect(find.text('AGI 70%'), findsOneWidget);
        expect(find.text('Last 14 days'), findsOneWidget);
        expect(find.textContaining('Apple Health · '), findsOneWidget);
        expect(find.text('Lv 10'), findsOneWidget);
        expect(find.text('Reached'), findsWidgets);
      },
    );
  });

  group('Log', () {
    testWidgets(
      'groups by day, filters, and offers the proof upgrade only where allowed',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container, start: '/log');
        expect(find.text('Log'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Self-logged'), findsOneWidget);

        await tester.tap(find.text('Self-logged'));
        await settle(tester, rounds: 2);
        expect(find.text('Upgrade with proof'), findsWidgets);
        expect(
          find.text('Sensor'),
          findsNothing,
          reason: 'only self-reported rows (and proof rows are not self)',
        );

        await tester.tap(find.text('Verified'));
        await settle(tester, rounds: 2);
        expect(find.text('Upgrade with proof'), findsNothing);
      },
    );

    testWidgets(
      '"See all" from a Breakdown limits the log to those skills and can be cleared',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container, start: '/log?skills=running');
        expect(find.textContaining('Showing Running'), findsOneWidget);
        await tester.tap(find.text('Clear'));
        await settle(tester, rounds: 2);
        expect(find.textContaining('Showing Running'), findsNothing);
      },
    );

    testWidgets(
      'upgrade with proof: validates the link, sends it, and surfaces server refusals',
      (tester) async {
        final env = await boot(tester);
        await pumpRouter(tester, env.container, start: '/log');
        await tester.tap(find.text('Self-logged'));
        await settle(tester, rounds: 2);
        await tester.tap(find.text('Upgrade with proof').first);
        await settle(tester, rounds: 3);
        await tester.pump(
          const Duration(seconds: 1),
        ); // let the sheet finish sliding up
        expect(find.text('Proof link'), findsOneWidget);

        ReButton send() => tester.widget<ReButton>(
          find.widgetWithText(ReButton, 'Attach proof'),
        );
        expect(send().onPressed, isNull, reason: 'no link yet');
        await tester.enterText(
          find.byType(TextField).last,
          'http://insecure.example.com/x',
        );
        await tester.pump();
        expect(send().onPressed, isNull, reason: 'https only');

        env.proof.failure = const ProofFailure('bad_url');
        await tester.enterText(
          find.byType(TextField).last,
          'https://www.strava.com/activities/1',
        );
        await tester.pump();
        await tester.tap(find.text('Attach proof'));
        await settle(tester, rounds: 3);
        expect(
          env.proof.calls.single.$2,
          'https://www.strava.com/activities/1',
        );
        expect(
          find.text('That does not look like a valid https link.'),
          findsOneWidget,
          reason: 'the sheet stays open and explains',
        );
      },
    );
  });

  group('Level-up modal', () {
    testWidgets(
      'shows from -> to, the gains and the next threshold; Let\'s go closes it',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final up = LevelUp(
          from: 27,
          to: 28,
          nextXp: 34900,
          gains: const [
            Gain(kind: 'attr', id: 'STR', name: 'STR', from: '34', to: '38'),
            Gain(
              kind: 'skill',
              id: 'calisthenics',
              name: 'Calisthenics',
              from: 'Lv 6',
              to: 'Lv 9',
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: buildReTheme(),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ReButton(
                    label: 'open',
                    onPressed: () => showLevelUp(context, up, null),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('LEVEL UP'), findsOneWidget);
        expect(find.text('27'), findsOneWidget);
        expect(find.text('28'), findsOneWidget);
        expect(find.text('Next level at 34,900 XP.'), findsOneWidget);
        expect(find.text('34'), findsOneWidget);
        expect(find.text('38'), findsOneWidget);
        expect(find.text('Calisthenics'), findsOneWidget);
        await tester.tap(find.text("Let's go"));
        await tester.pumpAndSettle();
        expect(find.text('LEVEL UP'), findsNothing);
      },
    );
  });

  group('Breakdown: capability from a watch', () {
    testWidgets(
      'a watch VO2max rates AGI without being a stored row, and the screen says so',
      (tester) async {
        final env = await boot(
          tester,
          tweak: (j) {
            j['capability_signals'] = [];
            for (final s in j['attribute_snapshots'] as List) {
              if (s['attr'] == 'AGI') {
                (s['reason'] as Map)['unrated'] = false;
                (s['reason'] as Map)['capability'] = {
                  'signal_id': 'hk:abc',
                  'percentile': 60,
                  'age_days': 3,
                  'age_weight': 1,
                };
              }
            }
          },
        );
        await pumpRouter(tester, env.container, start: '/attribute/AGI');
        expect(find.text('Watch reading'), findsOneWidget);
        expect(find.textContaining('60th percentile'), findsOneWidget);
        expect(
          find.textContaining('This half of AGI needs a measurement'),
          findsNothing,
        );
      },
    );
  });
}
