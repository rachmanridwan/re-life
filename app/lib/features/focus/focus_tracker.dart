/// One time the app left the foreground during a focus session.
class Interruption {
  const Interruption(this.atS, this.awayS);

  /// Seconds into the session when the app left the foreground.
  final int atS;

  /// Seconds it stayed away.
  final int awayS;

  Map<String, dynamic> toJson() => {'at_s': atS, 'away_s': awayS};
}

/// The limits the server applies (rules.focus): at most [maxInterruptions], each under [maxAwayS].
class FocusLimits {
  const FocusLimits({this.maxInterruptions = 2, this.maxAwayS = 30});
  final int maxInterruptions;
  final int maxAwayS;
}

/// What the app tells the server about a finished session. The server recomputes the verdict.
class FocusReport {
  const FocusReport({
    required this.tag,
    required this.plannedMin,
    required this.startedAt,
    required this.endedAt,
    required this.interruptions,
  });
  final String tag;
  final int plannedMin;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<Interruption> interruptions;

  Map<String, dynamic> toJson(String clientId) => {
    'client_id': clientId,
    'tag': tag,
    'planned_min': plannedMin,
    'started_at': startedAt.toUtc().toIso8601String(),
    'ended_at': endedAt.toUtc().toIso8601String(),
    'interruptions': [for (final i in interruptions) i.toJson()],
  };
}

/// Watches a focus session: when the app goes to the background the clock for that interruption
/// starts; when it comes back, the interruption is recorded. [isVerifiedSoFar] mirrors the server's
/// rule so the screen can warn ("one more and this session will not count"). The server is the
/// authority: this only reports what it saw.
class FocusTracker {
  FocusTracker({
    required this.tag,
    required this.plannedMin,
    required DateTime Function() now,
    this.limits = const FocusLimits(),
  }) : _now = now,
       startedAt = now();

  final String tag;
  final int plannedMin;
  final FocusLimits limits;
  final DateTime startedAt;
  final DateTime Function() _now;

  final List<Interruption> _done = [];
  DateTime? _awaySince;
  DateTime? _endedAt;

  bool get finished => _endedAt != null;
  bool get away => _awaySince != null;
  List<Interruption> get interruptions => List.unmodifiable(_done);

  Duration elapsed() => (_endedAt ?? _now()).difference(startedAt);

  /// How long this session has run, not counting time away.
  Duration focused() {
    final now = _endedAt ?? _now();
    var away = _done.fold<int>(0, (a, i) => a + i.awayS);
    if (_awaySince != null) away += now.difference(_awaySince!).inSeconds;
    final d = now.difference(startedAt) - Duration(seconds: away);
    return d.isNegative ? Duration.zero : d;
  }

  void onBackground() {
    if (finished || away) return;
    _awaySince = _now();
  }

  void onForeground() {
    final since = _awaySince;
    if (finished || since == null) return;
    final now = _now();
    _done.add(
      Interruption(
        since.difference(startedAt).inSeconds,
        now.difference(since).inSeconds,
      ),
    );
    _awaySince = null;
  }

  /// Interruptions left before the session stops counting (0 means one more spoils it).
  int get interruptionsLeft => (limits.maxInterruptions - _done.length).clamp(
    0,
    limits.maxInterruptions,
  );

  bool get isVerifiedSoFar {
    final long =
        _done.any((i) => i.awayS >= limits.maxAwayS) ||
        (_awaySince != null &&
            _now().difference(_awaySince!).inSeconds >= limits.maxAwayS);
    final count = _done.length + (_awaySince != null ? 1 : 0);
    return !long && count <= limits.maxInterruptions;
  }

  /// Ends the session. If the app is still in the background, that interruption runs to the end.
  FocusReport finish() {
    if (_awaySince != null) onForeground();
    _endedAt ??= _now();
    return FocusReport(
      tag: tag,
      plannedMin: plannedMin,
      startedAt: startedAt,
      endedAt: _endedAt!,
      interruptions: interruptions,
    );
  }
}
