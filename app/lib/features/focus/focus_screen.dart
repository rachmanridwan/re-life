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
import '../trials/trial_widgets.dart';
import 'focus_tracker.dart';

enum _Phase { setup, running, sending, result, failed }

/// TODO(owner): the distraction Shield (Screen Time / FamilyControls) needs Apple's entitlement; until it is
/// approved, verification is the foreground rule only.
///
/// A focus session: pick what you are working on and for how long, then stay in the app.
///
/// The app only reports when it left the foreground and for how long. The server re-judges the session
/// (at most two interruptions, each under 30 s) and decides whether it counts.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key, this.initialTag, this.initialMinutes});
  final String? initialTag;
  final int? initialMinutes;

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with WidgetsBindingObserver {
  static const _lengths = [2, 10, 25, 45, 60];

  late String _tag = MeasureStrings.focusTags.containsKey(widget.initialTag)
      ? widget.initialTag!
      : 'study';
  late int _minutes = widget.initialMinutes ?? 25;
  _Phase _phase = _Phase.setup;
  FocusTracker? _tracker;
  Timer? _timer;
  String _clientId = newClientId();
  late final AwakeLease _awake;
  FocusReport? _report;
  FocusSubmit? _result;
  String? _problem;
  bool _canResend = false;

  DateTime Function() get _now => ref.read(clockProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _awake = AwakeLease(ref.read(screenAwakeProvider));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _awake.release();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final t = _tracker;
    if (t == null || _phase != _Phase.running) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        t.onBackground();
      case AppLifecycleState.resumed:
        t.onForeground();
      case AppLifecycleState.inactive:
        break; // a pulled-down shade or an incoming call: still looking at the app
    }
    if (mounted) setState(() {});
  }

  FocusLimits get _limits {
    final d = ref.read(projectionProvider).value;
    return FocusLimits(
      maxInterruptions: d?.rule(['focus', 'max_interruptions'], 2).toInt() ?? 2,
      maxAwayS: d?.rule(['focus', 'max_interruption_s'], 30).toInt() ?? 30,
    );
  }

  void _start() {
    _tracker = FocusTracker(
      tag: _tag,
      plannedMin: _minutes,
      now: _now,
      limits: _limits,
    );
    _awake.acquire();
    setState(() => _phase = _Phase.running);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final t = _tracker!;
      if (t.elapsed().inSeconds >= _minutes * 60) {
        _finish();
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _finish() async {
    if (_phase != _Phase.running) return;
    _timer?.cancel();
    _awake.release();
    _report = _tracker!.finish();
    await _deliver();
  }

  Future<void> _deliver() async {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.sending;
      _canResend = false;
    });
    final r = await ref
        .read(measureServiceProvider)
        .submitFocus(_report!, _clientId);
    if (!mounted) return;
    if (r.ok) {
      final m = r.outcome!.actualMin;
      ref.read(analyticsProvider).track(AnalyticsEvent.focusSessionFinished, {
        'verified': r.outcome!.verified,
        'length': m < 5
            ? 'under_5'
            : (m < 15 ? '5_to_15' : (m < 30 ? '15_to_30' : 'over_30')),
      });
      await ref.read(projectionProvider.notifier).refresh();
      if (!mounted) return;
      setState(() {
        _result = r;
        _phase = _Phase.result;
      });
    } else {
      setState(() {
        _problem = MeasureStrings.focusError(r);
        _canResend =
            r.error == 'network' || (r.error?.startsWith('http_5') ?? false);
        _phase = _Phase.failed;
      });
    }
  }

  void _again() => setState(() {
    _phase = _Phase.setup;
    _tracker = null;
    _report = null;
    _problem = null;
    _clientId = newClientId();
  });

  void _cancel() {
    _timer?.cancel();
    _awake.release();
    leave(context, fallback: '/quests');
  }

  @override
  Widget build(BuildContext context) {
    switch (_phase) {
      case _Phase.setup:
        return MeasureFrame(
          title: MeasureStrings.focusTitle,
          onBack: () => leave(context, fallback: '/quests'),
          footer: DarkPrimaryButton(
            label: '${MeasureStrings.focusStart} · $_minutes min',
            onPressed: _start,
          ),
          children: [
            const InfoPanel(MeasureStrings.focusIntro),
            const SizedBox(height: 16),
            Text(
              'Working on',
              style: ReText.ui(13, weight: 600, color: ReColors.darkMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in MeasureStrings.focusTags.entries)
                  _Choice(
                    label: e.value,
                    selected: _tag == e.key,
                    onTap: () => setState(() => _tag = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'For how long',
              style: ReText.ui(13, weight: 600, color: ReColors.darkMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in {..._lengths, _minutes}.toList()..sort())
                  _Choice(
                    label: '$m min',
                    selected: _minutes == m,
                    onTap: () => setState(() => _minutes = m),
                  ),
              ],
            ),
          ],
        );
      case _Phase.running:
        return _running();
      case _Phase.sending:
        return MeasureFrame(
          title: MeasureStrings.focusTitle,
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
        final o = _result!.outcome!;
        return MeasureFrame(
          title: MeasureStrings.focusTitle,
          footer: DarkPrimaryButton(
            label: MeasureStrings.done,
            onPressed: () => leave(context, fallback: '/quests'),
          ),
          children: [
            const SizedBox(height: 24),
            Center(
              child: BigNumber(
                o.actualMin.toStringAsFixed(o.actualMin < 10 ? 1 : 0),
                'minutes of focus',
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: InfoPanel(
                MeasureStrings.focusResult(o),
                tone: o.verified
                    ? const Color(0xFF14532D)
                    : const Color(0xFF78350F),
              ),
            ),
          ],
        );
      case _Phase.failed:
        return MeasureFrame(
          title: MeasureStrings.focusTitle,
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

  Widget _running() {
    final t = _tracker!;
    final left = Duration(seconds: _minutes * 60) - t.elapsed();
    final ok = t.isVerifiedSoFar;
    return MeasureFrame(
      title: MeasureStrings.focusTitle,
      onBack: _cancel,
      footer: ReButton(
        label: MeasureStrings.focusEnd,
        variant: ReButtonVariant.secondary,
        expand: true,
        onPressed: _finish,
      ),
      children: [
        const SizedBox(height: 24),
        Center(
          child: BigNumber(
            clock(left.isNegative ? Duration.zero : left),
            '${MeasureStrings.focusTags[_tag]} · $_minutes min',
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          liveRegion: true,
          child: InfoPanel(
            ok
                ? MeasureStrings.interruptionsLeft(t.interruptionsLeft)
                : MeasureStrings.focusSpoiled,
            tone: ok ? null : const Color(0xFF78350F),
          ),
        ),
        const SizedBox(height: 12),
        const InfoPanel(MeasureStrings.focusLeft),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ReColors.accent : ReColors.darkRaised,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? ReColors.accent : ReColors.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: ReText.ui(14, weight: 500, color: ReColors.darkText),
        ),
      ),
    ),
  );
}
