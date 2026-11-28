import 'dart:math' as math;

/// One GPS fix.
class GpsFix {
  const GpsFix(this.at, this.lat, this.lon, this.accuracyM);
  final DateTime at;
  final double lat;
  final double lon;

  /// Horizontal accuracy in metres (smaller is better).
  final double accuracyM;
}

/// Great-circle distance in metres.
double haversineM(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0;
  const rad = math.pi / 180;
  final dLat = (lat2 - lat1) * rad;
  final dLon = (lon2 - lon1) * rad;
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1 * rad) *
          math.cos(lat2 * rad) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(h)));
}

/// The rules the server applies to the run (rules.trials.cooper), so the screen can warn early.
class CooperLimits {
  const CooperLimits({
    this.durationS = 720,
    this.gapAfterS = 5,
    this.maxGapTotalS = 20,
    this.maxSpeedMS = 9.0,
    this.maxAccuracyM = 65,
  });
  final int durationS;
  final int gapAfterS;
  final int maxGapTotalS;
  final double maxSpeedMS;

  /// Fixes less accurate than this are ignored (a poor fix would add phantom metres).
  final double maxAccuracyM;
}

/// Records a 12-minute run. Foreground only. Keeps [track] as [seconds since start, lat, lon] for the
/// server to measure and discard; the distance shown on screen is a live preview, never what counts.
class CooperRecorder {
  CooperRecorder({this.limits = const CooperLimits()});
  final CooperLimits limits;

  DateTime? _start;
  GpsFix? _last;
  double _meters = 0;
  double _gapS = 0;
  int _ignored = 0;
  final List<List<num>> _track = [];

  double get meters => _meters;

  /// Seconds the signal was missing beyond the allowance, summed.
  double get gapS => _gapS;
  int get ignoredFixes => _ignored;
  List<List<num>> get track => List.unmodifiable(_track);
  bool get started => _start != null;

  /// True when the run can no longer be accepted (too many gaps).
  bool get tooManyGaps => _gapS > limits.maxGapTotalS;

  Duration elapsed(DateTime now) =>
      _start == null ? Duration.zero : now.difference(_start!);
  bool done(DateTime now) => elapsed(now).inSeconds >= limits.durationS;

  /// Adds a fix. Returns false when it was ignored (inaccurate, out of order or a teleport).
  bool add(GpsFix f) {
    if (f.accuracyM > limits.maxAccuracyM) {
      _ignored++;
      return false;
    }
    _start ??= f.at;
    final last = _last;
    if (last != null) {
      final dt = f.at.difference(last.at).inMilliseconds / 1000;
      if (dt <= 0) {
        _ignored++;
        return false;
      }
      final d = haversineM(last.lat, last.lon, f.lat, f.lon);
      if (d / dt > limits.maxSpeedMS) {
        _ignored++;
        return false;
      }
      if (dt > limits.gapAfterS) _gapS += dt - limits.gapAfterS;
      _meters += d;
    }
    _last = f;
    _track.add([f.at.difference(_start!).inMilliseconds / 1000, f.lat, f.lon]);
    return true;
  }
}
