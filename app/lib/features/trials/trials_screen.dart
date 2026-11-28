import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/measure_service.dart';
import '../../core/cache/projection_providers.dart';
import '../../design_system/design_system.dart';
import '../../l10n/measure_strings.dart';
import 'trial_widgets.dart';

/// The three Trials, with the last result of each and when it can be retaken.
class TrialsScreen extends ConsumerWidget {
  const TrialsScreen({super.key});

  static const _rules = {
    'pushups': MeasureStrings.pushupsRule,
    'plank': MeasureStrings.plankRule,
    'cooper': MeasureStrings.cooperRule,
  };
  static const _icons = {
    'pushups': ReIconId.str,
    'plank': ReIconId.str,
    'cooper': ReIconId.running,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(projectionProvider).value;
    final now = ref.watch(clockProvider)();
    return MeasureFrame(
      title: MeasureStrings.trialsTitle,
      children: [
        const InfoPanel(MeasureStrings.trialsIntro),
        const SizedBox(height: 16),
        for (final t in const ['pushups', 'plank', 'cooper']) ...[
          Builder(
            builder: (context) {
              final last = d?.latestTrial(t);
              final wait = d?.trialCooldownDays(t, now) ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ReColors.darkRaised,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ReColors.darkBorderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ReIcon(_icons[t]!, size: 22, color: ReColors.darkIcon),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            MeasureStrings.name(t),
                            style: ReText.heading(18, color: ReColors.darkText),
                          ),
                        ),
                        if (wait > 0)
                          Text(
                            MeasureStrings.cooldown(wait),
                            style: ReText.ui(12, color: ReColors.darkMuted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _rules[t]!,
                      style: ReText.ui(
                        14,
                        color: ReColors.darkBody,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      last == null
                          ? 'Not taken yet'
                          : 'Last: ${MeasureStrings.lastResult(t, last.value)} · better than ${last.percentile.round()}%',
                      style: ReText.mono(13, color: ReColors.darkMuted),
                    ),
                    const SizedBox(height: 12),
                    ReButton(
                      label: wait > 0
                          ? MeasureStrings.cooldown(wait)
                          : MeasureStrings.start,
                      expand: true,
                      onPressed: wait > 0
                          ? null
                          : () => context.push('/trials/$t'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
