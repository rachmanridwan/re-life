import 'dart:math' as math;

import 'package:relife/features/trials/pose_math.dart';
import 'package:relife/features/trials/rep_counter.dart';

/// A side view whose elbow angle is [elbow] and whose shoulder-hip-ankle angle is [line], so a test
/// can say exactly what the body is doing. [conf] is the confidence of every landmark.
Map<Joint, Landmark> side(double elbow, double line, [double conf = 0.9]) {
  final e = elbow * math.pi / 180;
  final l = line * math.pi / 180;
  return {
    Joint.shoulder: Landmark(0, 0, conf),
    Joint.elbow: Landmark(1, 0, conf),
    Joint.wrist: Landmark(1 - math.cos(e), math.sin(e), conf),
    Joint.hip: Landmark(0, 2, conf),
    Joint.ankle: Landmark(2 * math.sin(l), 2 - 2 * math.cos(l), conf),
  };
}

PoseFrame frame(int ms, double elbow, {double line = 175, double conf = 0.9}) =>
    PoseFrame(Duration(milliseconds: ms), side(elbow, line, conf), const {});

/// Feeds a counter a smooth rep sequence: up -> down -> up, [n] times, at 10 frames per second.
PushupCounter doReps(
  int n, {
  double bottom = 80,
  double line = 175,
  PushupCounter? into,
  int startMs = 0,
}) {
  final c = into ?? PushupCounter();
  var t = startMs;
  void f(double elbow, [double ln = 175]) {
    c.onFrame(frame(t, elbow, line: ln));
    t += 100;
  }

  for (var i = 0; i < 3; i++) {
    f(170);
  }
  for (var r = 0; r < n; r++) {
    for (final a in [150.0, 120.0, bottom, 120.0, 150.0, 170.0]) {
      f(a, line);
    }
  }
  return c;
}
