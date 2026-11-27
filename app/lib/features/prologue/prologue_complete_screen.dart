import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../core/format.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import 'prologue_widgets.dart';

/// Prologue step 5. Finishing here starts the 2× newcomer boost and unlocks the Prologue rewards.
/// The server does that once, ever, so tapping twice (or replaying Training) never repeats it.
class PrologueCompleteScreen extends ConsumerStatefulWidget {
  const PrologueCompleteScreen({super.key});

  @override
  ConsumerState<PrologueCompleteScreen> createState() =>
      _PrologueCompleteScreenState();
}

class _PrologueCompleteScreenState
    extends ConsumerState<PrologueCompleteScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _finish({required bool skipTraining}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final service = ref.read(onboardingServiceProvider);
      await service.completePrologue();
      if (skipTraining) await service.training('dismiss');
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted) context.go(skipTraining ? '/' : '/training');
    } catch (e) {
      if (mounted)
        setState(
          () => _error = describeError(
            e,
            fallback:
                'Could not finish the Prologue. Check your connection and try again.',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final level = d?.character?.level ?? 1;
    final chapters = d?.chapters ?? const [];
    final pool = d?.character?.restedPool ?? 0;
    final rewards = <(ReIconId, String, String)>[
      (
        ReIconId.award,
        TutorialStrings.doneTitleReward,
        TutorialStrings.doneTitleRewardMeta,
      ),
      (
        ReIconId.star,
        TutorialStrings.doneFrameReward,
        TutorialStrings.doneFrameRewardMeta,
      ),
      (
        ReIconId.levelup,
        TutorialStrings.doneBoostReward,
        TutorialStrings.doneBoostRewardMeta,
      ),
      (
        ReIconId.sparkle,
        TutorialStrings.doneRestedReward(
          '${formatInt(pool > 0 ? pool : (d?.rule(['prologue', 'rested_xp'], 0) ?? 0))} XP',
        ),
        TutorialStrings.doneRestedRewardMeta,
      ),
    ];
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const PrologueProgress(step: 5),
            const SizedBox(height: 20),
            Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: ReColors.accent,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Center(
                    child: ReIcon(
                      ReIconId.trophy,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  TutorialStrings.doneTitle,
                  style: ReText.heading(30, color: ReColors.darkText),
                ),
                const SizedBox(height: 6),
                Text(
                  TutorialStrings.doneSubtitle(level),
                  style: ReText.ui(14, color: ReColors.darkMuted),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              TutorialStrings.doneRewards,
              style: ReText.ui(
                12,
                weight: 600,
                color: ReColors.darkMuted,
              ).copyWith(letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            for (final (icon, name, meta) in rewards)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: ReColors.darkRaised,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    ReIcon(icon, size: 20, color: ReColors.darkIcon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: ReText.ui(
                              14,
                              weight: 600,
                              color: ReColors.darkText,
                            ),
                          ),
                          Text(
                            meta,
                            style: ReText.ui(12, color: ReColors.darkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ReColors.darkBorderActive),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        TutorialStrings.doneTrainingTitle,
                        style: ReText.ui(
                          13,
                          weight: 600,
                          color: ReColors.darkText,
                        ),
                      ),
                      Text(
                        TutorialStrings.doneTrainingMeta,
                        style: ReText.ui(13, color: ReColors.darkMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < chapters.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: ReColors.darkRaised,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: ReIcon(
                                  _chapterIcon(chapters[i].n),
                                  size: 18,
                                  color: chapters[i].available
                                      ? ReColors.darkIcon
                                      : const Color(0xFF52525B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: ReText.ui(13, color: const Color(0xFFFBBF24)),
                ),
              ),
            ],
            const SizedBox(height: 22),
            DarkPrimaryButton(
              label: _busy ? 'Finishing…' : TutorialStrings.doneStart,
              onPressed: _busy ? null : () => _finish(skipTraining: false),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: _busy ? null : () => _finish(skipTraining: true),
                child: Text(
                  TutorialStrings.doneSkip,
                  style: ReText.ui(14, color: ReColors.darkMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

ReIconId _chapterIcon(int n) => switch (n) {
  1 => ReIconId.status,
  2 => ReIconId.str,
  3 => ReIconId.focus,
  4 => ReIconId.wil,
  5 => ReIconId.target,
  _ => ReIconId.treasury,
};
