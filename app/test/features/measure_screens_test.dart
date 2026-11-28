import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/measure_service.dart';
import 'package:relife/core/cache/onboarding_service.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/screen_awake.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/focus/focus_screen.dart';
import 'package:relife/features/focus/focus_tracker.dart';
import 'package:relife/features/trials/cooper_recorder.dart';
import 'package:relife/features/trials/gps_source.dart';
import 'package:relife/features/trials/pose_math.dart';
import 'package:relife/features/trials/pose_source.dart';
import 'package:relife/features/trials/trial_run_screen.dart';
import 'package:relife/features/trials/trials_screen.dart';
import 'package:relife/features/training/chapter_screens.dart';
import 'package:relife/l10n/measure_strings.dart';

import '../support/fonts.dart';
import '../support/pose_helpers.dart';
import '../support/projection_fixture.dart';

class FakeMeasure implements MeasureService {
  final trials = <Map<String, dynamic>>[];
  final focus = <Map<String, dynamic>>[];
  TrialSubmit Function(Map<String, dynamic> call)? onTrial;
  FocusSubmit Function(Map<String, dynamic> call)? onFocus;

  @override
  Future<TrialSubmit> submitTrial({
    required String trial,
    required String clientId,
    num? value,
    int? durationS,
    double? confidence,
    List<List<num>>? track,
  }) async {
    final call = {
      'trial': trial,
      'client_id': clientId,
      'value': value,
      'duration_s': durationS,
      'confidence': confidence,
      'track': track,
    };
    trials.add(call);
    return onTrial?.call(call) ??
        TrialSubmit.ok(
          TrialOutcome(
            trial: trial,
            value: (value ?? 2000).toDouble(),
            durationS: durationS ?? 60,
            percentile: 61.4,
            vo2max: trial == 'cooper' ? 38.2 : null,
          ),
        );
  }

  @override
  Future<FocusSubmit> submitFocus(FocusReport report, String clientId) async {
    final call = report.toJson(clientId);
    focus.add(call);
    return onFocus?.call(call) ??
        const FocusSubmit.ok(
          FocusOutcome(verified: true, actualMin: 2, unverifiedReason: null),
        );
  }
}

class FakePose implements PoseSource {
  final controller = StreamController<PoseFrame>.broadcast();
  Object? failStart;
  bool started = false;
  bool stopped = false;

  @override
  Stream<PoseFrame> get frames => controller.stream;
  @override
  Widget? preview() => null;
  @override
  Future<void> start() async {
    if (failStart != null) throw failStart!;
    started = true;
  }

  @override
  Future<void> stop() async => stopped = true;
}

class FakeGps implements GpsSource {
  final controller = StreamController<GpsFix>.broadcast();
  Object? failPrepare;
  @override
  Future<void> prepare() async {
    if (failPrepare != null) throw failPrepare!;
  }

  @override
  Stream<GpsFix> fixes() => controller.stream;
}

class FakeAwake implements ScreenAwake {
  final calls = <bool>[];
  bool get on => calls.isNotEmpty && calls.last;
  @override
  Future<void> set(bool on) async => calls.add(on);
}

class FakeOnboardingSvc implements OnboardingService {
  @override
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  }) async {}
  @override
  Future<void> setTargetClass(String classId) async {}
  @override
  Future<void> completePrologue() async {}
  @override
  Future<TrainingResult> training(String action, {int? chapter}) async =>
      const TrainingResult();
}

class Env {
  Env(this.measure, this.pose, this.gps, this.router, this.setNow, this.awake);
  final FakeAwake awake;
  final FakeMeasure measure;
  final FakePose pose;
  final FakeGps gps;
  final GoRouter router;
  final void Function(DateTime) setNow;
}

final _t0 = DateTime.utc(2026, 11, 28, 8);

Future<Env> boot(
  WidgetTester tester,
  String start, {
  void Function(Map<String, dynamic>)? tweak,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 1500 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  var now = _t0;
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    remote: FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
  );
  await tester.runAsync(() => t.repo.refresh());
  t.remote.failWith = Exception('offline');
  final measure = FakeMeasure();
  final pose = FakePose();
  final gps = FakeGps();
  final awake = FakeAwake();
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      appDatabaseProvider.overrideWithValue(t.db),
      measureServiceProvider.overrideWithValue(measure),
      onboardingServiceProvider.overrideWithValue(FakeOnboardingSvc()),
      poseSourceProvider.overrideWithValue(pose),
      gpsSourceProvider.overrideWithValue(gps),
      screenAwakeProvider.overrideWithValue(awake),
      clockProvider.overrideWithValue(() => now),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(
        path: '/quests',
        builder: (_, _) => const Scaffold(body: Text('QUESTS')),
      ),
      GoRoute(path: '/trials', builder: (_, _) => const TrialsScreen()),
      GoRoute(
        path: '/trials/:trial',
        builder: (_, s) => TrialRunScreen(trial: s.pathParameters['trial']!),
      ),
      GoRoute(
        path: '/focus',
        builder: (_, s) => FocusScreen(
          initialTag: s.uri.queryParameters['tag'],
          initialMinutes: int.tryParse(s.uri.queryParameters['minutes'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/training/:n/checklist',
        builder: (_, s) =>
            ChapterChecklistScreen(chapter: int.parse(s.pathParameters['n']!)),
      ),
      GoRoute(
        path: '/training/:n/reward',
        builder: (_, s) => const Scaffold(body: Text('REWARD')),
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
  return Env(measure, pose, gps, router, (d) => now = d, awake);
}

Future<void> settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Moves the screen's clock and lets its timers fire.
Future<void> advance(
  WidgetTester tester,
  Env env,
  DateTime to, {
  int rounds = 3,
}) async {
  env.setNow(to);
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Feeds clean push-up frames: [n] reps of up -> down -> up.
void feedReps(FakePose pose, int n) {
  void f(double elbow) =>
      pose.controller.add(PoseFrame(Duration.zero, side(elbow, 175), const {}));
  for (var i = 0; i < 3; i++) {
    f(170);
  }
  for (var r = 0; r < n; r++) {
    for (final a in [150.0, 120.0, 80.0, 120.0, 150.0, 170.0]) {
      f(a);
    }
  }
}

GpsFix fix(int s, double speed, {double acc = 5}) => GpsFix(
  _t0.add(Duration(seconds: s)),
  -6.2 + speed * s / 111195.0,
  106.8,
  acc,
);

void main() {
  group('Trials hub', () {
    testWidgets('lists the three Trials; a recent result starts the cooldown', (
      tester,
    ) async {
      await boot(
        tester,
        '/trials',
        tweak: (j) => j['trial_results'] = [
          {
            'id': 't1',
            'trial': 'pushups',
            'value': 32,
            'duration_s': 60,
            'vo2max': null,
            'percentile': 52.3,
            'taken_at': _t0.subtract(const Duration(days: 2)).toIso8601String(),
          },
        ],
      );
      expect(find.text('Push-ups'), findsOneWidget);
      expect(find.text('Plank'), findsOneWidget);
      expect(find.text('Cooper run'), findsOneWidget);
      expect(
        find.textContaining('Last: 32 reps · better than 52%'),
        findsOneWidget,
      );
      expect(find.text('Not taken yet'), findsNWidgets(2));
      expect(find.text('Again in 5 days'), findsWidgets);
      expect(
        tester
            .widgetList<ReButton>(find.byType(ReButton))
            .where((b) => b.onPressed == null),
        hasLength(1),
        reason: 'only the push-up Trial is in cooldown',
      );
    });

    testWidgets('after a week the Trial can be taken again', (tester) async {
      await boot(
        tester,
        '/trials',
        tweak: (j) => j['trial_results'] = [
          {
            'id': 't1',
            'trial': 'pushups',
            'value': 32,
            'duration_s': 60,
            'vo2max': null,
            'percentile': 52.3,
            'taken_at': _t0.subtract(const Duration(days: 8)).toIso8601String(),
          },
        ],
      );
      expect(find.textContaining('Again in'), findsNothing);
    });
  });

  group('push-up Trial', () {
    Future<Env> runReps(WidgetTester tester, {int reps = 5}) async {
      final env = await boot(tester, '/trials/pushups');
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(env.pose.started, isTrue);
      expect(find.text('3'), findsOneWidget, reason: 'a 3-second countdown');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      env.setNow(_t0);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester, rounds: 2);
      feedReps(env.pose, reps);
      await settle(tester, rounds: 2);
      return env;
    }

    testWidgets('counts reps live, then the server answers', (tester) async {
      final env = await runReps(tester);
      expect(find.text('5'), findsOneWidget, reason: 'live rep count');
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      expect(env.measure.trials, hasLength(1));
      final call = env.measure.trials.single;
      expect(call['trial'], 'pushups');
      expect(call['value'], 5);
      expect(call['duration_s'], inInclusiveRange(59, 62));
      expect(call['confidence'], greaterThan(0.7));
      expect(call['track'], isNull);
      expect(env.pose.stopped, isTrue, reason: 'the camera is released');
      expect(find.text(MeasureStrings.percentile(61.4)), findsOneWidget);
      expect(find.textContaining('STR'), findsOneWidget);
    });

    testWidgets('no reps counted: nothing is sent and the person is told', (
      tester,
    ) async {
      final env = await runReps(tester, reps: 0);
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      expect(env.measure.trials, isEmpty);
      expect(
        find.textContaining('No full push-ups were counted'),
        findsOneWidget,
      );
      expect(find.text(MeasureStrings.retry), findsOneWidget);
    });

    testWidgets('a server refusal is shown in plain words', (tester) async {
      final env = await runReps(tester);
      env.measure.onTrial = (_) =>
          const TrialSubmit.failed('rejected', reason: 'low_confidence');
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      expect(find.textContaining('could not see you clearly'), findsOneWidget);
      expect(find.text(MeasureStrings.retry), findsOneWidget);
    });

    testWidgets(
      'a dropped connection resends the SAME measurement under the same id',
      (tester) async {
        final env = await runReps(tester);
        var first = true;
        env.measure.onTrial = (_) {
          if (first) {
            first = false;
            return const TrialSubmit.failed('network');
          }
          return TrialSubmit.ok(
            const TrialOutcome(
              trial: 'pushups',
              value: 5,
              durationS: 60,
              percentile: 40,
              vo2max: null,
            ),
          );
        };
        await advance(tester, env, _t0.add(const Duration(seconds: 61)));
        await settle(tester);
        expect(
          find.textContaining('Could not reach the server'),
          findsOneWidget,
        );
        await tester.tap(find.text('Send again'));
        await settle(tester);
        expect(env.measure.trials, hasLength(2));
        expect(
          env.measure.trials[1]['client_id'],
          env.measure.trials[0]['client_id'],
        );
        expect(env.measure.trials[1]['value'], env.measure.trials[0]['value']);
        expect(find.text(MeasureStrings.percentile(40)), findsOneWidget);
      },
    );

    testWidgets('a refusal then Try again starts over with a new id', (
      tester,
    ) async {
      final env = await runReps(tester);
      env.measure.onTrial = (_) =>
          const TrialSubmit.failed('rejected', reason: 'wrong_duration');
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      await tester.tap(find.text(MeasureStrings.retry));
      await settle(tester);
      expect(find.text(MeasureStrings.start), findsOneWidget);
    });

    testWidgets('no camera access: the reason is shown and nothing starts', (
      tester,
    ) async {
      final env = await boot(tester, '/trials/pushups');
      env.pose.failStart = const PoseUnavailable(
        'Camera access is off. Turn it on in Settings to take this Trial.',
      );
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(find.textContaining('Camera access is off'), findsOneWidget);
      expect(find.text('3'), findsNothing);
    });

    testWidgets('a cooldown reply is explained', (tester) async {
      final env = await runReps(tester);
      env.measure.onTrial = (_) =>
          const TrialSubmit.failed('cooldown', days: 3);
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      expect(find.textContaining('retake it in 3 days'), findsOneWidget);
    });
  });

  group('plank Trial', () {
    testWidgets('times the hold and sends seconds', (tester) async {
      final env = await boot(tester, '/trials/plank');
      await tester.tap(find.text('Start'));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      env.setNow(_t0);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester, rounds: 2);
      // the screen stamps frames with its own clock: hold 20 s of good form
      for (var s = 0; s <= 20; s += 2) {
        env.setNow(_t0.add(Duration(seconds: s)));
        env.pose.controller.add(
          PoseFrame(Duration.zero, side(90, 175), const {}),
        );
        await tester.pump(const Duration(milliseconds: 250));
      }
      await tester.tap(find.text(MeasureStrings.stop));
      await settle(tester);
      final call = env.measure.trials.single;
      expect(call['trial'], 'plank');
      expect(call['value'], closeTo(20, 0.5));
      expect(call['duration_s'], isNull);
      expect(find.textContaining('Better than'), findsOneWidget);
    });

    testWidgets('stopping before the plank started sends nothing', (
      tester,
    ) async {
      final env = await boot(tester, '/trials/plank');
      await tester.tap(find.text('Start'));
      await settle(tester);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      env.setNow(_t0);
      await settle(tester, rounds: 2);
      await tester.tap(find.text(MeasureStrings.stop));
      await settle(tester);
      expect(env.measure.trials, isEmpty);
      expect(find.textContaining('too short'), findsOneWidget);
    });
  });

  group('Cooper run', () {
    Future<Env> startRun(WidgetTester tester) async {
      final env = await boot(tester, '/trials/cooper');
      await tester.tap(find.text('Start'));
      await settle(tester);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      env.setNow(_t0);
      await settle(tester, rounds: 2);
      return env;
    }

    testWidgets(
      'records the track, shows a live distance, and the server measures',
      (tester) async {
        final env = await startRun(tester);
        for (var s = 0; s <= 120; s += 3) {
          env.gps.controller.add(fix(s, 3.3));
        }
        await settle(tester, rounds: 2);
        expect(find.text('396'), findsOneWidget, reason: '3.3 m/s for 120 s');
        for (var s = 123; s <= 720; s += 3) {
          env.gps.controller.add(fix(s, 3.3));
        }
        await advance(tester, env, _t0.add(const Duration(seconds: 721)));
        await settle(tester);
        final call = env.measure.trials.single;
        expect(call['trial'], 'cooper');
        expect(
          call['value'],
          isNull,
          reason: 'the server measures the distance itself',
        );
        final track = call['track'] as List;
        expect(track.length, greaterThan(200));
        expect((track.first as List).first, 0);
        expect(find.textContaining('VO₂max estimate 38.2'), findsOneWidget);
      },
    );

    testWidgets('warns early when the GPS drops too often', (tester) async {
      final env = await startRun(tester);
      env.gps.controller.add(fix(0, 3));
      env.gps.controller.add(fix(60, 3));
      await settle(tester, rounds: 2);
      expect(find.textContaining('dropped too often'), findsOneWidget);
    });

    testWidgets('location off: the reason is shown', (tester) async {
      final env = await boot(tester, '/trials/cooper');
      env.gps.failPrepare = const GpsUnavailable(
        'Location services are off. Turn them on in Settings.',
      );
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(find.textContaining('Location services are off'), findsOneWidget);
    });

    testWidgets('stopping early does not submit', (tester) async {
      final env = await startRun(tester);
      await tester.tap(find.textContaining('Stop (this will not count)'));
      await settle(tester);
      expect(env.measure.trials, isEmpty);
    });
  });

  group('focus session', () {
    testWidgets('setup: pick a tag and a length, then start', (tester) async {
      final env = await boot(tester, '/focus?tag=reading&minutes=10');
      expect(find.text('Start focus · 10 min'), findsOneWidget);
      await tester.tap(find.text('Programming'));
      await tester.pump();
      await tester.tap(find.text('45 min'));
      await tester.pump();
      expect(find.text('Start focus · 45 min'), findsOneWidget);
      expect(env.measure.focus, isEmpty);
    });

    testWidgets(
      'a clean session: the report goes to the server and the verdict is shown',
      (tester) async {
        final env = await boot(tester, '/focus?tag=study&minutes=2');
        await tester.tap(find.text('Start focus · 2 min'));
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.textContaining('You can leave 2 more times'),
          findsOneWidget,
        );
        await advance(tester, env, _t0.add(const Duration(seconds: 121)));
        await settle(tester);
        final call = env.measure.focus.single;
        expect(call['tag'], 'study');
        expect(call['planned_min'], 2);
        expect(call['interruptions'], isEmpty);
        expect(find.textContaining('Verified'), findsOneWidget);
      },
    );

    testWidgets(
      'leaving the app is recorded as an interruption with its length',
      (tester) async {
        final env = await boot(tester, '/focus?tag=study&minutes=2');
        await tester.tap(find.text('Start focus · 2 min'));
        await tester.pump(const Duration(seconds: 1));
        env.setNow(_t0.add(const Duration(seconds: 30)));
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        env.setNow(_t0.add(const Duration(seconds: 42)));
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(
          find.textContaining('You can leave 1 more time '),
          findsOneWidget,
        );
        await advance(tester, env, _t0.add(const Duration(seconds: 121)));
        await settle(tester);
        expect(env.measure.focus.single['interruptions'], [
          {'at_s': 30, 'away_s': 12},
        ]);
      },
    );

    testWidgets('a notification-shade pull (inactive) is not an interruption', (
      tester,
    ) async {
      final env = await boot(tester, '/focus?tag=study&minutes=2');
      await tester.tap(find.text('Start focus · 2 min'));
      await tester.pump(const Duration(seconds: 1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await advance(tester, env, _t0.add(const Duration(seconds: 121)));
      await settle(tester);
      expect(env.measure.focus.single['interruptions'], isEmpty);
    });

    testWidgets('a third interruption warns that the session will not count', (
      tester,
    ) async {
      final env = await boot(tester, '/focus?tag=study&minutes=10');
      await tester.tap(find.text('Start focus · 10 min'));
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 3; i++) {
        env.setNow(_t0.add(Duration(seconds: 20 + i * 20)));
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        env.setNow(_t0.add(Duration(seconds: 25 + i * 20)));
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
      }
      expect(
        find.textContaining('will not count towards your stats'),
        findsOneWidget,
      );
    });

    testWidgets("the server's verdict is what is shown", (tester) async {
      final env = await boot(tester, '/focus?tag=study&minutes=2');
      env.measure.onFocus = (_) => const FocusSubmit.ok(
        FocusOutcome(
          verified: false,
          actualMin: 1.9,
          unverifiedReason: 'interruption_too_long',
        ),
      );
      await tester.tap(find.text('Start focus · 2 min'));
      await tester.pump(const Duration(seconds: 1));
      await advance(tester, env, _t0.add(const Duration(seconds: 121)));
      await settle(tester);
      expect(find.textContaining('30 seconds or more'), findsOneWidget);
      expect(find.textContaining('Verified'), findsNothing);
    });

    testWidgets('ending early still reports the session', (tester) async {
      final env = await boot(tester, '/focus?tag=study&minutes=25');
      await tester.tap(find.text('Start focus · 25 min'));
      await tester.pump(const Duration(seconds: 1));
      env.setNow(_t0.add(const Duration(minutes: 3)));
      await tester.tap(find.text(MeasureStrings.focusEnd));
      await settle(tester);
      final call = env.measure.focus.single;
      expect(call['planned_min'], 25);
      expect(
        DateTime.parse(
          call['ended_at'] as String,
        ).difference(DateTime.parse(call['started_at'] as String)).inMinutes,
        3,
      );
    });

    testWidgets(
      'a dropped connection resends the same report under the same id',
      (tester) async {
        final env = await boot(tester, '/focus?tag=study&minutes=2');
        var first = true;
        env.measure.onFocus = (_) {
          if (first) {
            first = false;
            return const FocusSubmit.failed('network');
          }
          return const FocusSubmit.ok(
            FocusOutcome(verified: true, actualMin: 2, unverifiedReason: null),
          );
        };
        await tester.tap(find.text('Start focus · 2 min'));
        await tester.pump(const Duration(seconds: 1));
        await advance(tester, env, _t0.add(const Duration(seconds: 121)));
        await settle(tester);
        await tester.tap(find.text('Send again'));
        await settle(tester);
        expect(env.measure.focus, hasLength(2));
        expect(
          env.measure.focus[1]['client_id'],
          env.measure.focus[0]['client_id'],
        );
        expect(
          env.measure.focus[1]['started_at'],
          env.measure.focus[0]['started_at'],
        );
        expect(find.textContaining('Verified'), findsOneWidget);
      },
    );
  });

  group('the screen stays awake only while something is running', () {
    testWidgets('push-ups: on from the countdown, off when the run ends', (
      tester,
    ) async {
      final env = await boot(tester, '/trials/pushups');
      expect(env.awake.calls, isEmpty);
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(env.awake.on, isTrue);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      env.setNow(_t0);
      await settle(tester, rounds: 2);
      feedReps(env.pose, 3);
      await advance(tester, env, _t0.add(const Duration(seconds: 61)));
      await settle(tester);
      expect(env.awake.calls, [true, false]);
    });

    testWidgets('a camera that will not start never turns it on', (
      tester,
    ) async {
      final env = await boot(tester, '/trials/pushups');
      env.pose.failStart = const PoseUnavailable('no');
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(env.awake.calls, isEmpty);
    });

    testWidgets('Cooper: stopping early turns it off', (tester) async {
      final env = await boot(tester, '/trials/cooper');
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(env.awake.on, isTrue);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      env.setNow(_t0);
      await settle(tester, rounds: 2);
      await tester.tap(find.textContaining('Stop (this will not count)'));
      await settle(tester);
      expect(env.awake.calls, [true, false]);
    });

    testWidgets('leaving the screen mid-run (back, a deep link) turns it off', (
      tester,
    ) async {
      final env = await boot(tester, '/trials/plank');
      await tester.tap(find.text('Start'));
      await settle(tester);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      env.setNow(_t0);
      await settle(tester, rounds: 2);
      expect(env.awake.on, isTrue);
      env.router.go('/');
      await settle(tester);
      expect(env.awake.calls, [true, false]);
    });

    testWidgets('focus: on at the start, off when it ends', (tester) async {
      final env = await boot(tester, '/focus?tag=study&minutes=2');
      expect(env.awake.calls, isEmpty);
      await tester.tap(find.text('Start focus · 2 min'));
      await tester.pump(const Duration(seconds: 1));
      expect(env.awake.on, isTrue);
      await advance(tester, env, _t0.add(const Duration(seconds: 121)));
      await settle(tester);
      expect(env.awake.calls, [true, false]);
    });

    testWidgets('focus: leaving mid-session turns it off', (tester) async {
      final env = await boot(tester, '/focus?tag=study&minutes=10');
      await tester.tap(find.text('Start focus · 10 min'));
      await tester.pump(const Duration(seconds: 1));
      env.router.go('/');
      await settle(tester);
      expect(env.awake.calls, [true, false]);
    });
  });

  group('Training chapters 2 and 3', () {
    testWidgets(
      'chapter 2: the step ticks from a real Trial result and the claim opens',
      (tester) async {
        await boot(tester, '/training/2/checklist');
        expect(find.text('0 / 2'), findsOneWidget);
        final claim = tester.widget<ReButton>(
          find.widgetWithText(ReButton, 'Claim chapter reward'),
        );
        expect(claim.onPressed, isNull);
        expect(find.text('Take the push-up Trial'), findsOneWidget);
      },
    );

    testWidgets(
      'chapter 2 is done once the server has stored a push-up result',
      (tester) async {
        await boot(
          tester,
          '/training/2/checklist',
          tweak: (j) => j['trial_results'] = [
            {
              'id': 't1',
              'trial': 'pushups',
              'value': 20,
              'duration_s': 60,
              'vo2max': null,
              'percentile': 40,
              'taken_at': _t0.toIso8601String(),
            },
          ],
        );
        expect(find.text('2 / 2'), findsOneWidget);
      },
    );

    testWidgets('a plank does not tick the push-up chapter', (tester) async {
      await boot(
        tester,
        '/training/2/checklist',
        tweak: (j) => j['trial_results'] = [
          {
            'id': 't1',
            'trial': 'plank',
            'value': 60,
            'duration_s': 60,
            'vo2max': null,
            'percentile': 40,
            'taken_at': _t0.toIso8601String(),
          },
        ],
      );
      expect(find.text('0 / 2'), findsOneWidget);
    });

    testWidgets(
      'chapter 3: only a verified session of the right length ticks it',
      (tester) async {
        Map<String, dynamic> session(bool verified, double min) => {
          'id': 'f$verified$min',
          'tag': 'study',
          'skill_id': 'study',
          'actual_min': min,
          'started_at': _t0.toIso8601String(),
          'ended_at': _t0.add(Duration(minutes: min.ceil())).toIso8601String(),
          'verified': verified,
          'unverified_reason': verified ? null : 'too_many_interruptions',
        };
        await boot(
          tester,
          '/training/3/checklist',
          tweak: (j) =>
              j['focus_sessions'] = [session(false, 10), session(true, 1)],
        );
        expect(find.text('0 / 2'), findsOneWidget);
        await boot(
          tester,
          '/training/3/checklist',
          tweak: (j) => j['focus_sessions'] = [session(true, 2.5)],
        );
        expect(find.text('2 / 2'), findsOneWidget);
      },
    );
  });
}
