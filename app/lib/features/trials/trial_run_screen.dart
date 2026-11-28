import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics.dart';
import '../../core/analytics/analytics_providers.dart';
import '../../core/cache/measure_service.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/screen_awake.dart';
import '../../design_system/design_system.dart';
import '../../l10n/measure_strings.dart';
import '../prologue/prologue_widgets.dart';
import 'cooper_recorder.dart';
import 'gps_source.dart';
import 'plank_tracker.dart';
import 'pose_math.dart';
import 'pose_source.dart';
import 'rep_counter.dart';
import 'trial_widgets.dart';

enum _Phase { setup, countdown, running, sending, result, failed }

/// One Trial from start to result: push-ups (camera), plank (camera) or the Cooper run (GPS).
///
/// The phone only measures. What it sends (a count, a duration, a confidence; for the run, the GPS
/// points) is re-checked by the server, which decides what counts and looks up the rating. The result
/// shown is the server's answer, never the phone's own number.
class TrialRunScreen extends ConsumerStatefulWidget {
  const TrialRunScreen({super.key, required this.trial});

  /// 'pushups' | 'plank' | 'cooper'
  final String trial;

  @override
  ConsumerState<TrialRunScreen> createState() => _TrialRunScreenState();
}

class _TrialRunScreenState extends ConsumerState<TrialRunScreen>
    with WidgetsBindingObserver {
  _Phase _phase = _Phase.setup;
  String? _problem;
  int _countdown = 3;
  Timer? _timer;
  StreamSubscription<Object?>? _sub;
  PoseSource? _pose;
  late DateTime _t0;
  Duration _elapsed = Duration.zero;
  String _clientId = newClientId();
  late final AwakeLease _awake;

  // measuring
  PushupCounter _reps = PushupCounter();
  PlankTracker _plank = PlankTracker();
  CooperRecorder? _run;
  bool _wasAway = false;

  // What to send, kept so a dropped connection can resend the SAME measurement under the same id.
  Future<TrialSubmit> Function()? _send;
  bool _canResend = false;

  // result
  TrialOutcome? _outcome;

  bool get _isCooper => widget.trial == 'cooper';
  bool get _isPushups => widget.trial == 'pushups';

  DateTime Function() get _now => ref.read(clockProvider);

  num _rule(List<String> path, num fallback) =>
      ref.read(projectionProvider).value?.rule(path, fallback) ?? fallback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _awake = AwakeLease(ref.read(screenAwakeProvider));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_phase != _Phase.running) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _wasAway = true;
    }
    if (state == AppLifecycleState.resumed && _wasAway && mounted)
      setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _sub?.cancel();
    _awake.release();
    super.dispose();
  }

  // ---------------------------------------------------------------- flow

  Future<void> _begin() async {
    setState(() => _problem = null);
    try {
      if (_isCooper) {
        await ref.read(gpsSourceProvider).prepare();
      } else {
        _pose = ref.read(poseSourceProvider);
        await _pose!.start();
      }
    } on PoseUnavailable catch (e) {
      if (mounted) setState(() => _problem = e.message);
      return;
    } on GpsUnavailable catch (e) {
      if (mounted) setState(() => _problem = e.message);
      return;
    } catch (_) {
      if (mounted) {
        setState(
          () => _problem = _isCooper
              ? 'Location could not start. Try again.'
              : 'The camera could not start. Try again.',
        );
      }
      return;
    }
    if (!mounted) return;
    _awake.acquire();
    setState(() {
      _phase = _Phase.countdown;
      _countdown = 3;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_countdown <= 1) {
        t.cancel();
        _run0();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _run0() {
    _t0 = _now();
    _elapsed = Duration.zero;
    if (_isCooper) {
      _run = CooperRecorder(
        limits: CooperLimits(
          durationS: _rule(['trials', 'cooper', 'duration_s'], 720).toInt(),
          gapAfterS: _rule(['trials', 'cooper', 'gap_after_s'], 5).toInt(),
          maxGapTotalS: _rule([
            'trials',
            'cooper',
            'max_gap_total_s',
          ], 20).toInt(),
          maxSpeedMS: _rule([
            'trials',
            'cooper',
            'max_speed_m_s',
          ], 9).toDouble(),
        ),
      );
      _sub = ref.read(gpsSourceProvider).fixes().listen((f) {
        _run!.add(f);
        if (mounted) setState(() {});
      }, onError: (_) {});
    } else {
      _sub = _pose!.frames.listen((raw) {
        // One clock for everything: frames are stamped with time since the run began.
        final f = PoseFrame(_now().difference(_t0), raw.left, raw.right);
        if (_isPushups) {
          _reps.onFrame(f);
        } else {
          _plank.onFrame(f);
        }
        if (mounted) setState(() {});
      });
    }
    setState(() => _phase = _Phase.running);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _phase != _Phase.running) return;
    final e = _now().difference(_t0);
    final limitS = _isCooper
        ? _rule(['trials', 'cooper', 'duration_s'], 720)
        : _isPushups
        ? _rule(['trials', 'pushups', 'duration_s'], 60)
        : double.infinity;
    if (!_isPushups && !_isCooper) _plank.onTick(e);
    setState(() => _elapsed = e);
    if (e.inMilliseconds >= limitS * 1000 ||
        (!_isPushups && !_isCooper && _plank.ended)) {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (_phase != _Phase.running) return;
    _timer?.cancel();
    _awake.release();
    await _sub?.cancel();
    _sub = null;
    await _pose?.stop();
    if (!mounted) return;
    setState(() => _phase = _Phase.sending);

    final svc = ref.read(measureServiceProvider);
    final id = _clientId;
    if (_isPushups) {
      final res = _reps.finish();
      if (res.count < 1) {
        return _fail(
          MeasureStrings.trialError(
            const TrialSubmit.failed('rejected', reason: 'no_reps'),
          ),
        );
      }
      final secs = _elapsed.inSeconds.clamp(1, 600);
      _send = () => svc.submitTrial(
        trial: 'pushups',
        clientId: id,
        value: res.count,
        durationS: secs,
        confidence: res.averageConfidence,
      );
    } else if (_isCooper) {
      final track = _run!.track;
      if (track.length < 2) {
        return _fail(
          MeasureStrings.trialError(
            const TrialSubmit.failed('rejected', reason: 'too_few_points'),
          ),
        );
      }
      _send = () =>
          svc.submitTrial(trial: 'cooper', clientId: id, track: track);
    } else {
      final res = _plank.finish();
      if (res.seconds < _rule(['trials', 'plank', 'min_s'], 5)) {
        return _fail(
          MeasureStrings.trialError(
            const TrialSubmit.failed('rejected', reason: 'too_short'),
          ),
        );
      }
      final held = double.parse(res.seconds.toStringAsFixed(1));
      _send = () => svc.submitTrial(
        trial: 'plank',
        clientId: id,
        value: held,
        confidence: res.averageConfidence,
      );
    }
    await _deliver();
  }

  Future<void> _deliver() async {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.sending;
      _canResend = false;
    });
    final r = await _send!();
    if (!mounted) return;
    // Which Trial and whether it was accepted: never the count, the time or the distance.
    ref.read(analyticsProvider).track(AnalyticsEvent.trialTaken, {
      'trial': widget.trial,
      'accepted': r.ok,
    });
    if (r.ok) {
      await ref.read(projectionProvider.notifier).refresh();
      if (!mounted) return;
      setState(() {
        _outcome = r.outcome;
        _phase = _Phase.result;
      });
    } else {
      // A dropped connection resends the same measurement; a refusal needs a fresh attempt.
      final network =
          r.error == 'network' || (r.error?.startsWith('http_5') ?? false);
      _fail(MeasureStrings.trialError(r), resend: network);
    }
  }

  void _fail(String message, {bool resend = false}) {
    if (!mounted) return;
    setState(() {
      _problem = message;
      _canResend = resend;
      _phase = _Phase.failed;
    });
  }

  /// A fresh attempt: new counters, a new id.
  void _again() => setState(() {
    _phase = _Phase.setup;
    _problem = null;
    _clientId = newClientId();
    _reps = PushupCounter();
    _plank = PlankTracker();
    _run = null;
    _send = null;
    _wasAway = false;
    _elapsed = Duration.zero;
  });

  // ---------------------------------------------------------------- views

  String get _setupText => switch (widget.trial) {
    'pushups' => MeasureStrings.pushupsSetup,
    'plank' => MeasureStrings.plankSetup,
    _ => MeasureStrings.cooperSetup,
  };

  @override
  Widget build(BuildContext context) {
    final name = MeasureStrings.name(widget.trial);
    switch (_phase) {
      case _Phase.setup:
        return MeasureFrame(
          title: name,
          footer: DarkPrimaryButton(
            label: MeasureStrings.start,
            onPressed: _begin,
          ),
          children: [
            InfoPanel(_setupText),
            if (_problem != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _problem!,
                  style: ReText.ui(
                    14,
                    color: const Color(0xFFFBBF24),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        );
      case _Phase.countdown:
        return MeasureFrame(
          title: name,
          onBack: _cancel,
          children: [
            const SizedBox(height: 40),
            Center(child: BigNumber('$_countdown', MeasureStrings.get)),
          ],
        );
      case _Phase.running:
        return _running(name);
      case _Phase.sending:
        return MeasureFrame(
          title: name,
          onBack: () {},
          children: const [
            SizedBox(height: 60),
            Center(child: CircularProgressIndicator()),
            SizedBox(height: 16),
            Center(
              child: Text(
                MeasureStrings.sending,
                style: TextStyle(color: ReColors.darkMuted),
              ),
            ),
          ],
        );
      case _Phase.result:
        return _result(name);
      case _Phase.failed:
        return MeasureFrame(
          title: name,
          footer: DarkPrimaryButton(
            label: _canResend ? 'Send again' : MeasureStrings.retry,
            onPressed: _canResend ? _deliver : _again,
          ),
          children: [
            Semantics(
              liveRegion: true,
              child: InfoPanel(_problem ?? '', tone: const Color(0xFF78350F)),
            ),
          ],
        );
    }
  }

  void _cancel() {
    _timer?.cancel();
    _awake.release();
    _sub?.cancel();
    _pose?.stop();
    leave(context);
  }

  Widget _running(String name) {
    final preview = _isCooper ? null : _pose?.preview();
    final total = _isCooper
        ? _rule(['trials', 'cooper', 'duration_s'], 720).toInt()
        : _rule(['trials', 'pushups', 'duration_s'], 60).toInt();
    final big = _isPushups
        ? BigNumber('${_reps.count}', 'push-ups')
        : _isCooper
        ? BigNumber('${(_run?.meters ?? 0).round()}', 'metres')
        : BigNumber(_plank.seconds.toStringAsFixed(0), 'seconds held');
    final remaining = _isPushups || _isCooper
        ? Duration(seconds: total) - _elapsed
        : _elapsed;
    return MeasureFrame(
      title: name,
      onBack: _cancel,
      footer: _isPushups
          ? null
          : ReButton(
              label: _isCooper
                  ? 'Stop (this will not count)'
                  : MeasureStrings.stop,
              variant: ReButtonVariant.secondary,
              expand: true,
              onPressed: _isCooper ? _cancel : _finish,
            ),
      children: [
        if (preview != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(height: 220, child: preview),
          ),
        const SizedBox(height: 20),
        Center(child: big),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _isPushups || _isCooper
                ? clock(remaining.isNegative ? Duration.zero : remaining)
                : clock(_elapsed),
            style: ReText.mono(22, color: ReColors.darkIcon),
          ),
        ),
        const SizedBox(height: 16),
        if (_isCooper) ...[
          InfoPanel(
            _run != null && _run!.tooManyGaps
                ? 'The GPS signal has dropped too often, so this run will not be accepted. You can stop and try again somewhere open.'
                : _wasAway
                ? 'The app was not in front for a while. If the GPS lost you for long, this run will not be accepted.'
                : MeasureStrings.keepOpen,
            tone: _run != null && _run!.tooManyGaps
                ? const Color(0xFF78350F)
                : null,
          ),
        ] else if (!_isPushups && !_plank.holding)
          const InfoPanel(
            'Get into position. The clock starts when your body is straight.',
          ),
      ],
    );
  }

  Widget _result(String name) {
    final o = _outcome!;
    return MeasureFrame(
      title: name,
      footer: DarkPrimaryButton(
        label: MeasureStrings.done,
        onPressed: () => leave(context),
      ),
      children: [
        const SizedBox(height: 24),
        Center(
          child: BigNumber('${o.value.round()}', MeasureStrings.unit(o.trial)),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            MeasureStrings.percentile(o.percentile),
            textAlign: TextAlign.center,
            style: ReText.heading(20, color: ReColors.darkText),
          ),
        ),
        if (o.vo2max != null) ...[
          const SizedBox(height: 6),
          Center(
            child: Text(
              'VO₂max estimate ${o.vo2max!.toStringAsFixed(1)}',
              style: ReText.mono(14, color: ReColors.darkIcon),
            ),
          ),
        ],
        const SizedBox(height: 20),
        InfoPanel(MeasureStrings.ratedNote(o.trial)),
      ],
    );
  }
}
