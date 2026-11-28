import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics.dart';
import '../../core/analytics/analytics_providers.dart';
import '../../core/cache/onboarding_service.dart';
import '../../core/cache/projection_providers.dart';
import '../../design_system/design_system.dart';

ReIconId chapterIcon(int n) => switch (n) {
  1 => ReIconId.status,
  2 => ReIconId.str,
  3 => ReIconId.focus,
  4 => ReIconId.wil,
  5 => ReIconId.target,
  _ => ReIconId.treasury,
};

/// Words for a refused Training action.
String trainingError(TrainingResult r) => switch (r.error) {
  'not_available' =>
    'This chapter arrives with ${r.arrives ?? 'a later update'}.',
  'not_ready' => 'Not done yet. Finish the steps first.',
  'chapters_open' => 'Clear or skip every available chapter first.',
  'prologue_not_complete' => 'Finish the Prologue first.',
  _ => 'Something went wrong. Check your connection and try again.',
};

/// Runs a Training action and refreshes the cache. Returns the result.
Future<TrainingResult> runTraining(
  WidgetRef ref,
  String action, {
  int? chapter,
}) async {
  try {
    final r = await ref
        .read(onboardingServiceProvider)
        .training(action, chapter: chapter);
    if (r.ok) {
      await ref.read(projectionProvider.notifier).refresh();
      // Chapter 6 is left out: clearing it needs an expense, which would say the person uses Treasury.
      if (chapter != null &&
          chapter <= 5 &&
          (action == 'clear' || action == 'skip')) {
        ref.read(analyticsProvider).track(AnalyticsEvent.trainingChapter, {
          'chapter': chapter,
          'action': action == 'clear' ? 'cleared' : 'skipped',
        });
      }
    }
    return r;
  } catch (_) {
    return const TrainingResult(error: 'network');
  }
}

/// A dark-theme row used on the Training screens.
class DarkRow extends StatelessWidget {
  const DarkRow({
    super.key,
    required this.icon,
    required this.label,
    required this.text,
    this.iconColor = ReColors.darkIcon,
  });
  final ReIconId icon;
  final String label;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF16161B),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF22222A)),
    ),
    child: Row(
      children: [
        ReIcon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: ReText.ui(11, weight: 600, color: ReColors.darkMuted),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: ReText.ui(14, weight: 500, color: ReColors.darkText),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
