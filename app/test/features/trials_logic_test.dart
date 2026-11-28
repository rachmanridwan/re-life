import 'package:flutter_test/flutter_test.dart';
import 'package:relife/features/focus/focus_tracker.dart';
import 'package:relife/features/trials/cooper_recorder.dart';
import 'package:relife/features/trials/plank_tracker.dart';
import 'package:relife/features/trials/pose_math.dart';
import 'package:relife/features/trials/rep_counter.dart';

import '../support/pose_helpers.dart';

void main() {
  group('pose math', () {
    test('angleDeg measures the angle at the middle point', () {
      expect(
        angleDeg(
          const Landmark(1, 0, 1),
          const Landmark(0, 0, 1),
          const Landmark(0, 1, 1),
        ),
        closeTo(90, 1e-9),
      );
      expect(
        angleDeg(
          const Landmark(-1, 0, 1),
          const Landmark(0, 0, 1),
          const Landmark(1, 0, 1),
        ),
        closeTo(180, 1e-9),
      );
    });

    test('the synthetic side builder hits the angles it promises', () {
      final a = bodyAngles(frame(0, 100, line: 170))!;
      expect(a.elbow, closeTo(100, 1e-6));
      expect(a.bodyLine, closeTo(170, 1e-6));
    });

    test('a frame with a shaky landmark gives no angles', () {
      expect(
        bodyAngles(PoseFrame(Duration.zero, side(90, 175, 0.3), const {})),
        isNull,
      );
      expect(bodyAngles(PoseFrame(Duration.zero, const {}, const {})), isNull);
    });

    test('the better-seen side is used', () {
      final f = PoseFrame(
        Duration.zero,
        side(90, 175, 0.2),
        side(90, 175, 0.9),
      );
      expect(f.bestSide[Joint.elbow]!.confidence, 0.9);
    });
  });

  group('push-up counter', () {
    test('counts clean reps', () {
      expect(doReps(10).count, 10);
      expect(doReps(1).count, 1);
      expect(doReps(0).count, 0);
    });

    test('the same count is found over many sessions (within one rep)', () {
      // The acceptance bar is +-1 against a manual count on a real device; this is the logic half.
      for (var n = 5; n <= 50; n += 5) {
        expect(
          (doReps(n).count - n).abs(),
          lessThanOrEqualTo(1),
          reason: '$n reps',
        );
      }
    });

    test('half reps (never below the down threshold) are not counted', () {
      expect(doReps(8, bottom: 125).count, 0);
    });

    test('a sagging or piking body does not count', () {
      expect(doReps(6, line: 130).count, 0);
    });

    test('one bad frame in the middle of the descent spoils that rep only', () {
      final c = PushupCounter();
      doReps(2, into: c);
      var t = 10000;
      for (final a in [
        (150.0, 175.0),
        (110.0, 175.0),
        (80.0, 120.0),
        (110.0, 175.0),
        (170.0, 175.0),
      ]) {
        c.onFrame(frame(t, a.$1, line: a.$2));
        t += 100;
      }
      expect(c.count, 2, reason: 'the broken rep is not counted');
      doReps(3, into: c, startMs: 12000);
      expect(c.count, 5);
    });

    test('jitter around either threshold never double counts', () {
      final c = PushupCounter();
      var t = 0;
      void f(double a) {
        c.onFrame(frame(t, a));
        t += 50;
      }

      for (final a in [170, 160, 156, 154, 157, 153, 152]) {
        f(a.toDouble());
      }
      for (final a in [140, 101, 99, 101, 98, 102, 99]) {
        f(a.toDouble());
      }
      for (final a in [120, 154, 156, 154, 158, 170]) {
        f(a.toDouble());
      }
      expect(c.count, 1);
    });

    test('it waits for locked-out arms before the first rep', () {
      final c = PushupCounter();
      var t = 0;
      for (final a in [90.0, 80.0, 90.0, 170.0]) {
        c.onFrame(frame(t, a));
        t += 100;
      }
      expect(c.count, 0, reason: 'starting at the bottom is not a rep');
      expect(c.phase, RepPhase.up);
    });

    test(
      'untrusted frames are skipped and reported, and confidence is averaged',
      () {
        final c = PushupCounter();
        c.onFrame(frame(0, 170, conf: 0.9));
        c.onFrame(
          PoseFrame(
            const Duration(milliseconds: 100),
            side(80, 175, 0.2),
            const {},
          ),
        );
        c.onFrame(frame(200, 170, conf: 0.7));
        final r = c.finish();
        expect(r.framesUsed, 2);
        expect(r.framesSkipped, 1);
        expect(r.averageConfidence, closeTo(0.8, 1e-9));
      },
    );

    test('a standing person with a straight arm never counts', () {
      final c = PushupCounter();
      for (var i = 0; i < 100; i++) {
        c.onFrame(frame(i * 100, 175));
      }
      expect(c.count, 0);
    });
  });

  group('plank tracker', () {
    PlankTracker run(Iterable<(int, double, double)> frames) {
      final t = PlankTracker();
      for (final (ms, elbow, line) in frames) {
        t.onFrame(frame(ms, elbow, line: line));
      }
      return t;
    }

    test('times a hold from the first good frame to the last', () {
      final t = run([
        for (var ms = 0; ms <= 30000; ms += 100) (ms, 90.0, 175.0),
      ]);
      expect(t.seconds, closeTo(30, 1e-9));
      expect(t.holding, isTrue);
    });

    test('a one-second wobble does not end the hold', () {
      final t = run([
        for (var ms = 0; ms <= 20000; ms += 100)
          (ms, 90.0, (ms >= 8000 && ms < 9000) ? 120.0 : 175.0),
      ]);
      expect(t.ended, isFalse);
      expect(t.seconds, closeTo(20, 1e-9));
    });

    test(
      'losing form for longer than the grace ends it, without adding the grace',
      () {
        final t = run([
          for (var ms = 0; ms <= 15000; ms += 100)
            (ms, 90.0, ms <= 10000 ? 175.0 : 120.0),
        ]);
        expect(t.ended, isTrue);
        expect(t.seconds, closeTo(10, 1e-9));
        // frames after the end change nothing
        t.onFrame(frame(16000, 90));
        expect(t.seconds, closeTo(10, 1e-9));
      },
    );

    test('a stalled camera ends it through onTick', () {
      final t = run([
        for (var ms = 0; ms <= 5000; ms += 100) (ms, 90.0, 175.0),
      ]);
      t.onTick(const Duration(seconds: 6));
      expect(t.ended, isFalse);
      t.onTick(const Duration(seconds: 9));
      expect(t.ended, isTrue);
      expect(t.seconds, closeTo(5, 1e-9));
    });

    test('nothing held means zero', () {
      expect(
        run([
          for (var ms = 0; ms < 5000; ms += 100) (ms, 170.0, 100.0),
        ]).seconds,
        0,
      );
    });

    test('hands-up and forearm planks both count; a crumpled arm does not', () {
      expect(run([(0, 170.0, 175.0), (100, 170.0, 175.0)]).holding, isTrue);
      expect(run([(0, 90.0, 175.0), (100, 90.0, 175.0)]).holding, isTrue);
      expect(run([(0, 30.0, 175.0), (100, 30.0, 175.0)]).holding, isFalse);
    });
  });

  group('focus tracker', () {
    late DateTime now;
    FocusTracker make() =>
        FocusTracker(tag: 'study', plannedMin: 25, now: () => now);
    setUp(() => now = DateTime.utc(2026, 11, 28, 8));

    test('a session with no interruptions is verified so far', () {
      final t = make();
      now = now.add(const Duration(minutes: 25));
      expect(t.isVerifiedSoFar, isTrue);
      final r = t.finish();
      expect(r.interruptions, isEmpty);
      expect(r.endedAt.difference(r.startedAt).inMinutes, 25);
    });

    test(
      'two short interruptions are fine and time away is not focused time',
      () {
        final t = make();
        now = now.add(const Duration(minutes: 5));
        t.onBackground();
        now = now.add(const Duration(seconds: 12));
        t.onForeground();
        now = now.add(const Duration(minutes: 5));
        t.onBackground();
        now = now.add(const Duration(seconds: 29));
        t.onForeground();
        expect(t.isVerifiedSoFar, isTrue);
        expect(t.interruptionsLeft, 0);
        expect(t.interruptions.map((i) => (i.atS, i.awayS)), [
          (300, 12),
          (612, 29),
        ]);
        expect(
          t.focused().inSeconds,
          600,
          reason: '10 min 41 s on the clock, 41 s away',
        );
      },
    );

    test('focused time excludes time away', () {
      final t = make();
      now = now.add(const Duration(minutes: 10));
      t.onBackground();
      now = now.add(const Duration(seconds: 20));
      t.onForeground();
      now = now.add(const Duration(minutes: 5));
      expect(t.elapsed().inSeconds, 15 * 60 + 20);
      expect(t.focused().inSeconds, 15 * 60);
    });

    test('a third interruption spoils it', () {
      final t = make();
      for (var i = 0; i < 3; i++) {
        now = now.add(const Duration(minutes: 1));
        t.onBackground();
        now = now.add(const Duration(seconds: 3));
        t.onForeground();
        expect(t.isVerifiedSoFar, i < 2);
      }
    });

    test('30 seconds away spoils it, even before the app returns', () {
      final t = make();
      now = now.add(const Duration(minutes: 1));
      t.onBackground();
      now = now.add(const Duration(seconds: 29));
      expect(t.isVerifiedSoFar, isTrue);
      now = now.add(const Duration(seconds: 1));
      expect(t.isVerifiedSoFar, isFalse);
    });

    test('ending while away records that interruption up to the end', () {
      final t = make();
      now = now.add(const Duration(minutes: 20));
      t.onBackground();
      now = now.add(const Duration(minutes: 2));
      final r = t.finish();
      expect(r.interruptions.single.awayS, 120);
      expect(t.finished, isTrue);
      // finishing twice, or events after the end, change nothing
      t.onForeground();
      t.onBackground();
      expect(t.finish().interruptions.length, 1);
    });

    test('the report is what the server expects', () {
      final t = make();
      now = now.add(const Duration(minutes: 1));
      t.onBackground();
      now = now.add(const Duration(seconds: 7));
      t.onForeground();
      now = now.add(const Duration(minutes: 1));
      final j = t.finish().toJson('cid');
      expect(j['client_id'], 'cid');
      expect(j['tag'], 'study');
      expect(j['planned_min'], 25);
      expect(j['started_at'], '2026-11-28T08:00:00.000Z');
      expect(j['interruptions'], [
        {'at_s': 60, 'away_s': 7},
      ]);
    });

    test('limits come from the rules', () {
      final t = FocusTracker(
        tag: 'study',
        plannedMin: 10,
        now: () => now,
        limits: const FocusLimits(maxInterruptions: 0, maxAwayS: 5),
      );
      t.onBackground();
      now = now.add(const Duration(seconds: 1));
      t.onForeground();
      expect(t.isVerifiedSoFar, isFalse);
    });
  });

  group('Cooper recorder', () {
    final t0 = DateTime.utc(2026, 11, 28, 8);
    GpsFix fix(int s, double speed, {double acc = 5}) => GpsFix(
      t0.add(Duration(seconds: s)),
      -6.2 + speed * s / 111195.0,
      106.8,
      acc,
    );

    CooperRecorder runAt(
      double speed, {
      int seconds = 720,
      int every = 3,
      bool Function(int)? skip,
    }) {
      final r = CooperRecorder();
      for (var s = 0; s <= seconds; s += every) {
        if (skip != null && skip(s)) continue;
        r.add(fix(s, speed));
      }
      return r;
    }

    test('measures the distance of a steady run', () {
      final r = runAt(3.3);
      expect(r.meters, closeTo(3.3 * 720, 10));
      expect(r.gapS, 0);
      expect(r.done(t0.add(const Duration(seconds: 720))), isTrue);
      expect(r.done(t0.add(const Duration(seconds: 700))), isFalse);
      expect(r.track.first, [0, closeTo(-6.2, 1e-9), 106.8]);
    });

    test('inaccurate fixes are ignored and counted', () {
      final r = CooperRecorder();
      r.add(fix(0, 3));
      expect(r.add(fix(3, 3, acc: 200)), isFalse);
      expect(r.add(fix(6, 3)), isTrue);
      expect(r.ignoredFixes, 1);
    });

    test('a teleport is ignored, and the next good fix carries on', () {
      final r = CooperRecorder();
      r.add(fix(0, 3));
      r.add(fix(3, 3));
      expect(
        r.add(GpsFix(t0.add(const Duration(seconds: 6)), -6.1, 106.8, 5)),
        isFalse,
      );
      expect(r.add(fix(9, 3)), isTrue);
      expect(r.meters, closeTo(27, 1));
    });

    test(
      'a signal hole is counted beyond the allowance, and can sink the run',
      () {
        final r = runAt(3.3, skip: (s) => s > 100 && s < 130);
        expect(r.gapS, closeTo(28, 0.5), reason: 'a 33 s hole, 5 s allowed');
        expect(r.tooManyGaps, isTrue);
        expect(
          runAt(3.3, skip: (s) => s > 100 && s < 110).tooManyGaps,
          isFalse,
        );
      },
    );

    test('out-of-order fixes are ignored', () {
      final r = CooperRecorder();
      r.add(fix(10, 3));
      expect(r.add(fix(5, 3)), isFalse);
    });
  });
}
