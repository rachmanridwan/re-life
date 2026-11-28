import 'pose_math.dart';
import 'rep_counter.dart';

class PlankResult {
  const PlankResult({required this.seconds, required this.averageConfidence});
  final double seconds;
  final double averageConfidence;
}

/// Times a plank hold. The hold starts at the first frame with a straight body line and ends when the
/// form is lost, or no pose is seen, for longer than [grace]. The result is the time from the start
/// to the last good frame, so the grace period is never added to a hold. Pure.
class PlankTracker {
  PlankTracker({
    this.config = const PoseConfig(),
    this.grace = const Duration(milliseconds: 2500),
    this.elbowMinDeg = 60,
  });
  final PoseConfig config;
  final Duration grace;

  /// A plank is held on the forearms (about 90 degrees) or the hands (straight arms): anything
  /// above this counts. Below it the person is not holding a plank.
  final double elbowMinDeg;

  Duration? _start;
  Duration? _lastGood;
  bool _ended = false;
  int _used = 0;
  double _confSum = 0;

  bool get holding => _start != null && !_ended;
  bool get ended => _ended;

  /// Seconds held so far (to the last good frame).
  double get seconds =>
      _start == null ? 0 : (_lastGood! - _start!).inMilliseconds / 1000;

  /// Returns true while the hold is still on.
  bool onFrame(PoseFrame f) {
    if (_ended) return false;
    final a = bodyAngles(f, minConfidence: config.minLandmarkConfidence);
    final good =
        a != null &&
        a.bodyLine >= config.bodyLineMinDeg &&
        a.elbow >= elbowMinDeg;
    if (good) {
      _start ??= f.at;
      _lastGood = f.at;
      _used++;
      _confSum += a.confidence;
      return true;
    }
    if (_start != null && f.at - _lastGood! > grace) _ended = true;
    return !_ended;
  }

  /// Call when time passes without frames (the camera stalled): ends the hold if the grace ran out.
  void onTick(Duration now) {
    if (_start != null && !_ended && now - _lastGood! > grace) _ended = true;
  }

  PlankResult finish() => PlankResult(
    seconds: seconds,
    averageConfidence: _used == 0 ? 0 : _confSum / _used,
  );
}
