import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/measure_service.dart' show clockProvider;
import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/cache/quests_service.dart' show ServiceFailure;
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';
import 'inn_logic.dart';

/// The Inn: rest mode for illness, travel or a break. Declines pause and rest days do not count against
/// habits or classes; they earn no XP either. A limited number of days a year.
class InnScreen extends ConsumerStatefulWidget {
  const InnScreen({super.key});

  @override
  ConsumerState<InnScreen> createState() => _InnScreenState();
}

class _InnScreenState extends ConsumerState<InnScreen> {
  int _days = 3;
  bool _busy = false;
  String? _message;

  Future<void> _run(Future<void> Function() job, String done) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await job();
      // The server rebuilds what depends on rest days, then the cache reloads.
      await ref.read(questsServiceProvider).refreshProjection();
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted) setState(() => _message = done);
    } catch (e) {
      if (mounted)
        setState(
          () => _message = e is ServiceFailure
              ? e.message
              : describeError(e, fallback: 'Could not save. Try again.'),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final today = isoDay(ref.watch(clockProvider)());
    final perYear = d?.rule(['inn', 'days_per_rolling_year'], 30).toInt() ?? 30;
    final minStay = d?.rule(['inn', 'min_stay_days'], 3).toInt() ?? 3;
    final stays = d?.innStays ?? const <InnStay>[];
    final left = innDaysLeft(stays, today, perYear);
    final active = activeStay(stays, today);
    final canStart = active == null && left >= minStay;
    final days = _days.clamp(minStay, left < minStay ? minStay : left);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            DetailHeader(
              title: 'The Inn',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/settings'),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rest without losing ground', style: ReText.heading(18)),
                  const SizedBox(height: 6),
                  Text(
                    'While you rest at the Inn your attributes do not decline, and the days do not count against your habits or your classes. Rest days earn no XP. You have $perYear rest days a year.',
                    style: ReText.ui(
                      14,
                      color: ReColors.bodyOnLight,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ReProgressBar(
                    value: perYear == 0 ? 0 : (perYear - left) / perYear,
                    height: 8,
                    color: ReColors.earned,
                    semanticLabel: 'Rest days used this year',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${perYear - left} of $perYear rest days used in the last year · $left left',
                    style: ReText.mono(13, color: ReColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (active != null)
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You are resting at the Inn",
                      style: ReText.heading(16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Until ${active.end} · ${DateTime.parse(active.end).difference(DateTime.parse(today)).inDays + 1} ${DateTime.parse(active.end).difference(DateTime.parse(today)).inDays == 0 ? 'day' : 'days'} left',
                      style: ReText.ui(14, color: ReColors.muted),
                    ),
                    const SizedBox(height: 12),
                    ReButton(
                      label: 'Back to normal days from today',
                      expand: true,
                      onPressed: _busy
                          ? null
                          : () => _run(
                              () => ref
                                  .read(innServiceProvider)
                                  .endNow(
                                    id: active.id,
                                    startDay: active.start,
                                    today: today,
                                  ),
                              'Welcome back. Today counts as a normal day.',
                            ),
                    ),
                  ],
                ),
              )
            else
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Start a stay', style: ReText.heading(16)),
                    const SizedBox(height: 4),
                    Text(
                      canStart
                          ? 'It starts today and lasts the days you choose (at least $minStay).'
                          : left < minStay
                          ? 'Not enough rest days are left this year to start a stay of $minStay days.'
                          : '',
                      style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ReIconButton(
                          icon: ReIconId.back,
                          semanticLabel: 'Fewer days',
                          onPressed: canStart && days > minStay
                              ? () => setState(() => _days = days - 1)
                              : null,
                        ),
                        Semantics(
                          liveRegion: true,
                          child: Text('$days days', style: ReText.heading(22)),
                        ),
                        Transform.flip(
                          flipX: true,
                          child: ReIconButton(
                            icon: ReIconId.back,
                            semanticLabel: 'More days',
                            onPressed: canStart && days < left
                                ? () => setState(() => _days = days + 1)
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ReButton(
                      label: 'Start the Inn · $days days',
                      expand: true,
                      onPressed: !canStart || _busy
                          ? null
                          : () => _run(
                              () => ref
                                  .read(innServiceProvider)
                                  .start(startDay: today, days: days),
                              'Rest well. Declines are paused.',
                            ),
                    ),
                  ],
                ),
              ),
            if (_message != null) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  _message!,
                  style: ReText.ui(13, color: ReColors.muted),
                ),
              ),
            ],
            if (stays.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Past stays', style: ReText.heading(16)),
              const SizedBox(height: 8),
              for (final s in stays.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '${s.start} to ${s.end} · ${s.days} ${s.days == 1 ? 'day' : 'days'}',
                    style: ReText.ui(14, color: ReColors.muted),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
