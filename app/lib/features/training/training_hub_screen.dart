import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import '../prologue/prologue_widgets.dart';
import 'training_common.dart';

/// The Training hub: chapters in any order, skippable as a whole or one by one. Chapters whose
/// feature has not shipped (Trials, focus sessions) are listed but not playable, and do not count
/// toward finishing; they switch on through the rules when that feature arrives.
class TrainingHubScreen extends ConsumerStatefulWidget {
  const TrainingHubScreen({super.key});

  @override
  ConsumerState<TrainingHubScreen> createState() => _TrainingHubScreenState();
}

class _TrainingHubScreenState extends ConsumerState<TrainingHubScreen> {
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Remembers the attribute values Training began with (the finale's "before"); the server keeps only the first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ob = ref.read(projectionProvider).value?.onboarding;
      if (ob != null && ob.prologueDone && ob.trainingStartedAt == null)
        runTraining(ref, 'start');
    });
  }

  Future<void> _finish() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final r = await runTraining(ref, 'finish');
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      context.go('/training/finale');
    } else {
      setState(() => _message = trainingError(r));
    }
  }

  Future<void> _skipAll() async {
    setState(() => _busy = true);
    final r = await runTraining(ref, 'dismiss');
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      context.go('/');
    } else {
      setState(() => _message = trainingError(r));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final chapters = d?.chapters ?? const <ChapterInfo>[];
    final playable = chapters.where((c) => c.available).toList();
    final resolved = playable.where((c) => c.resolved).length;
    final allResolved = playable.isNotEmpty && resolved == playable.length;
    final done = d?.onboarding?.trainingDone ?? false;
    final firstQuests = d?.firstQuests ?? const <QuestInfo>[];
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Back to status',
                  excludeSemantics: true,
                  onTap: () => context.go('/'),
                  child: InkWell(
                    onTap: () => context.go('/'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ReColors.darkRaised,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: ReIcon(
                          ReIconId.back,
                          size: 20,
                          color: ReColors.darkText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    TutorialStrings.hubTitle,
                    style: ReText.heading(18, color: ReColors.darkText),
                  ),
                ),
                Text(
                  '$resolved / ${playable.length}',
                  style: ReText.mono(
                    13,
                    weight: 500,
                    color: ReColors.darkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ReProgressBar(
              value: playable.isEmpty ? 0 : resolved / playable.length,
              height: 6,
              color: const Color(0xFF818CF8),
              semanticLabel: 'Training progress',
            ),
            const SizedBox(height: 14),
            const FutureYouBubble(
              text: TutorialStrings.hubFutureYou,
              compact: true,
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, box) {
                final w = (box.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final c in chapters)
                      _ChapterCard(
                        width: w,
                        chapter: c,
                        onTap: c.available
                            ? () => context.push('/training/${c.n}')
                            : null,
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            Text(
              TutorialStrings.hubFirstQuests,
              style: ReText.ui(
                12,
                weight: 600,
                color: ReColors.darkMuted,
              ).copyWith(letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            if (firstQuests.isEmpty)
              for (final (name, meta) in TutorialStrings.firstQuestPreview)
                _QuestLine(name: name, meta: meta, done: false)
            else
              for (final q in firstQuests)
                _QuestLine(
                  name: q.title,
                  meta: q.done ? 'Done' : _questMeta(q),
                  done: q.done,
                ),
            if (_message != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _message!,
                  style: ReText.ui(13, color: const Color(0xFFFBBF24)),
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (!done)
              DarkPrimaryButton(
                label: _busy ? 'One moment…' : TutorialStrings.hubFinish,
                onPressed: allResolved && !_busy ? _finish : null,
              ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: _busy
                    ? null
                    : (done ? () => context.go('/') : _skipAll),
                child: Text(
                  done ? 'Back to my status window' : TutorialStrings.hubSkip,
                  style: ReText.ui(14, color: ReColors.darkMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _questMeta(QuestInfo q) => switch (q.type) {
    'touch_grass' =>
      'Best so far ${q.progress.round()} / ${q.target.round()} min',
    'streak_7' => '${q.progress.round()} / ${q.target.round()} days',
    _ => 'Checks itself',
  };
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.width,
    required this.chapter,
    required this.onTap,
  });
  final double width;
  final ChapterInfo chapter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final copy = TutorialStrings.chapters[chapter.n]!;
    final cleared = chapter.cleared;
    final locked = !chapter.available;
    final state = locked
        ? '${TutorialStrings.hubLater} ${chapter.arrives ?? 'later'}'
        : cleared
        ? 'Cleared'
        : chapter.status == 'skipped'
        ? 'Skipped'
        : '~${copy.minutes} min';
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: 'Chapter ${chapter.n}: ${copy.title}. $state',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Opacity(
          opacity: locked ? 0.55 : 1,
          child: Container(
            width: width,
            constraints: const BoxConstraints(minHeight: 124),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF16161B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: cleared
                    ? const Color(0xFF14532D)
                    : const Color(0xFF22222A),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: cleared
                            ? const Color(0xFF14532D)
                            : const Color(0xFF26262E),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: ReIcon(
                          cleared
                              ? ReIconId.check
                              : (locked
                                    ? ReIconId.lock
                                    : chapterIcon(chapter.n)),
                          size: 18,
                          color: cleared
                              ? const Color(0xFF86EFAC)
                              : Colors.white,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        state,
                        textAlign: TextAlign.right,
                        style: ReText.mono(
                          11,
                          weight: 500,
                          color: cleared
                              ? const Color(0xFF86EFAC)
                              : ReColors.darkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  copy.title,
                  style: ReText.ui(15, weight: 600, color: ReColors.darkText),
                ),
                const SizedBox(height: 4),
                Text(
                  copy.lesson,
                  style: ReText.ui(12, color: ReColors.darkMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestLine extends StatelessWidget {
  const _QuestLine({
    required this.name,
    required this.meta,
    required this.done,
  });
  final String name;
  final String meta;
  final bool done;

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
        ReIcon(
          done ? ReIconId.check : ReIconId.target,
          size: 20,
          color: done ? const Color(0xFF86EFAC) : ReColors.darkIcon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: ReText.ui(14, weight: 500, color: ReColors.darkText),
              ),
              Text(meta, style: ReText.ui(12, color: ReColors.darkMuted)),
            ],
          ),
        ),
      ],
    ),
  );
}
