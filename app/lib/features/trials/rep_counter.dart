import 'pose_math.dart';

/// Detection tuning. These are camera-geometry thresholds, not game numbers; the game rules the
/// server applies (confidence floor, rate limit, duration) live in the rules config.
class PoseConfig {
  const PoseConfig({
    this.downBelowDeg = 100,
    this.upAboveDeg = 155,
    this.bodyLineMinDeg = 150,
    this.minLandmarkConfidence = 0.5,
  });

  /// Elbow angle below this is the bottom of a push-up ("chest to about fist height").
  final double downBelowDeg;

  /// Elbow angle above this is the locked-out top.
  final double upAboveDeg;

  /// Shoulder-hip-ankle angle below this means sagging or piking: the rep does not count.
  final double bodyLineMinDeg;
  final double minLandmarkConfidence;
}

enum RepPhase { waiting, up, down }

class RepUpdate {
  const RepUpdate({
    required this.count,
    required this.phase,
    required this.counted,
    required this.formOk,
  });
  final int count;
  final RepPhase phase;

  /// True on the frame that completed a rep.
  final bool counted;

  /// False while the body line is broken (the person is told to straighten up).
  final bool formOk;
}

class PushupResult {
  const PushupResult({
    required this.count,
    required this.averageConfidence,
    required this.framesUsed,
    required this.framesSkipped,
  });
  final int count;
  final double averageConfidence;
  final int framesUsed;
  final int framesSkipped;
}

/// Counts full push-ups from pose frames: a rep is a trip from locked-out arms (elbow above
/// [PoseConfig.upAboveDeg]) down below [PoseConfig.downBelowDeg] and back up, with a straight body
/// line the whole way down. The gap between the two thresholds is hysteresis, so jitter near either
/// one never counts twice. Pure: frames in, a count out.
class PushupCounter {
  PushupCounter([this.config = const PoseConfig()]);
  final PoseConfig config;

  RepPhase _phase = RepPhase.waiting;
  bool _repFormOk = true;
  int _count = 0;
  int _used = 0;
  int _skipped = 0;
  double _confSum = 0;

  int get count => _count;
  RepPhase get phase => _phase;

  RepUpdate onFrame(PoseFrame f) {
    final a = bodyAngles(f, minConfidence: config.minLandmarkConfidence);
    if (a == null) {
      _skipped++;
      return RepUpdate(
        count: _count,
        phase: _phase,
        counted: false,
        formOk: true,
      );
    }
    _used++;
    _confSum += a.confidence;
    final lineOk = a.bodyLine >= config.bodyLineMinDeg;
    var counted = false;
    switch (_phase) {
      case RepPhase.waiting:
        // Start only from a locked-out, straight body: it is the first "up".
        if (a.elbow >= config.upAboveDeg && lineOk) _phase = RepPhase.up;
      case RepPhase.up:
        if (a.elbow <= config.downBelowDeg) {
          _phase = RepPhase.down;
          _repFormOk = lineOk;
        }
      case RepPhase.down:
        if (!lineOk) _repFormOk = false;
        if (a.elbow >= config.upAboveDeg) {
          if (_repFormOk) {
            _count++;
            counted = true;
          }
          _phase = RepPhase.up;
        }
    }
    return RepUpdate(
      count: _count,
      phase: _phase,
      counted: counted,
      formOk: lineOk,
    );
  }

  PushupResult finish() => PushupResult(
    count: _count,
    averageConfidence: _used == 0 ? 0 : _confSum / _used,
    framesUsed: _used,
    framesSkipped: _skipped,
  );
}
