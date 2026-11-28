import 'dart:math' as math;

/// One body landmark in image coordinates. Only angles and ratios are used, so the camera's rotation
/// and mirroring do not matter.
class Landmark {
  const Landmark(this.x, this.y, this.confidence);
  final double x;
  final double y;

  /// 0..1: how sure the detector is that the point is where it says.
  final double confidence;
}

enum Joint { shoulder, elbow, wrist, hip, ankle }

/// The landmarks of one side of the body at one instant. Video frames never leave the device and are
/// not kept: this small set of numbers is all the counter sees.
class PoseFrame {
  const PoseFrame(this.at, this.left, this.right);
  final Duration at;
  final Map<Joint, Landmark> left;
  final Map<Joint, Landmark> right;

  /// The side the camera sees best (side-on, one arm is hidden).
  Map<Joint, Landmark> get bestSide =>
      _score(left) >= _score(right) ? left : right;

  static double _score(Map<Joint, Landmark> side) => side.isEmpty
      ? 0
      : side.values.fold<double>(0, (a, l) => a + l.confidence) / side.length;
}

/// The angle in degrees at [b] between the segments b-a and b-c (0..180).
double angleDeg(Landmark a, Landmark b, Landmark c) {
  final v1x = a.x - b.x;
  final v1y = a.y - b.y;
  final v2x = c.x - b.x;
  final v2y = c.y - b.y;
  final n = math.sqrt(v1x * v1x + v1y * v1y) * math.sqrt(v2x * v2x + v2y * v2y);
  if (n == 0) return 180;
  final cos = ((v1x * v2x + v1y * v2y) / n).clamp(-1.0, 1.0);
  return math.acos(cos) * 180 / math.pi;
}

/// What a counter needs from one frame, or null when too few landmarks are trusted.
class BodyAngles {
  const BodyAngles({
    required this.elbow,
    required this.bodyLine,
    required this.confidence,
  });

  /// Shoulder-elbow-wrist.
  final double elbow;

  /// Shoulder-hip-ankle: ~180 when the body is a straight plank.
  final double bodyLine;

  /// Mean confidence of the five landmarks used.
  final double confidence;
}

BodyAngles? bodyAngles(PoseFrame f, {double minConfidence = 0.5}) {
  final s = f.bestSide;
  if (!Joint.values.every(s.containsKey)) return null;
  final pts = Joint.values.map((j) => s[j]!).toList();
  if (pts.any((p) => p.confidence < minConfidence)) return null;
  return BodyAngles(
    elbow: angleDeg(s[Joint.shoulder]!, s[Joint.elbow]!, s[Joint.wrist]!),
    bodyLine: angleDeg(s[Joint.shoulder]!, s[Joint.hip]!, s[Joint.ankle]!),
    confidence: pts.fold<double>(0, (a, p) => a + p.confidence) / pts.length,
  );
}
