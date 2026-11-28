import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import '../prologue/prologue_widgets.dart';
import '../quests/add_todo_sheet.dart';
import '../privacy/privacy_providers.dart';
import '../treasury/treasury_repository.dart';
import 'training_common.dart';

Widget _backSquare(BuildContext context, String to) => Semantics(
  button: true,
  label: 'Back to Training',
  excludeSemantics: true,
  onTap: () => context.go(to),
  child: InkWell(
    onTap: () => context.go(to),
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: ReColors.darkRaised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: ReIcon(ReIconId.back, size: 20, color: ReColors.darkText),
      ),
    ),
  ),
);

/// Chapter intro: what you will learn and do, spoken by Future You. Skippable.
class ChapterIntroScreen extends ConsumerStatefulWidget {
  const ChapterIntroScreen({super.key, required this.chapter});
  final int chapter;

  @override
  ConsumerState<ChapterIntroScreen> createState() => _ChapterIntroScreenState();
}

class _ChapterIntroScreenState extends ConsumerState<ChapterIntroScreen> {
  bool _busy = false;
  String? _message;

  Future<void> _skip() async {
    setState(() => _busy = true);
    final r = await runTraining(ref, 'skip', chapter: widget.chapter);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      context.go('/training');
    } else {
      setState(() => _message = trainingError(r));
    }
  }

  void _start() => switch (widget.chapter) {
    1 => context.go('/?tour=1'),
    _ => context.push('/training/${widget.chapter}/checklist'),
  };

  @override
  Widget build(BuildContext context) {
    final copy = TutorialStrings.chapters[widget.chapter];
    if (copy == null) return const Scaffold(backgroundColor: ReColors.darkBase);
    final d = ref.watch(projectionProvider).value;
    final total = d?.chapters.length ?? 6;
    final info = d?.chapters.where((c) => c.n == widget.chapter).firstOrNull;
    final available = info?.available ?? true;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                _backSquare(context, '/training'),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Training · chapter ${widget.chapter} of $total',
                    style: ReText.ui(13, color: ReColors.darkMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'CHAPTER ${widget.chapter}',
              style: ReText.mono(
                13,
                weight: 500,
                color: const Color(0xFF818CF8),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              copy.title,
              style: ReText.heading(
                34,
                color: ReColors.darkText,
              ).copyWith(height: 1.05),
            ),
            const SizedBox(height: 20),
            FutureYouBubble(text: copy.speech),
            const SizedBox(height: 20),
            DarkRow(
              icon: ReIconId.wil,
              iconColor: const Color(0xFFFBBF24),
              label: TutorialStrings.introLearn,
              text: copy.learn,
            ),
            DarkRow(
              icon: ReIconId.quests,
              iconColor: ReColors.darkIcon,
              label: TutorialStrings.introDo,
              text: copy.doIt,
            ),
            DarkRow(
              icon: ReIconId.sparkle,
              iconColor: const Color(0xFF86EFAC),
              label: TutorialStrings.introReward,
              text: copy.reward,
            ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(
                _message!,
                style: ReText.ui(13, color: const Color(0xFFFBBF24)),
              ),
            ],
            const SizedBox(height: 20),
            DarkPrimaryButton(
              label: available
                  ? '${TutorialStrings.introStart} · ${copy.minutes} min'
                  : '${TutorialStrings.hubLater} ${info?.arrives ?? 'later'}',
              onPressed: available && !_busy ? _start : null,
            ),
            const SizedBox(height: 4),
            if (available)
              Center(
                child: TextButton(
                  onPressed: _busy ? null : _skip,
                  child: Text(
                    TutorialStrings.introSkip,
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

/// A checklist step: ticks itself from real data.
class _Step {
  const _Step(this.name, this.meta, this.icon, this.done);
  final String name;
  final String meta;
  final ReIconId icon;
  final bool done;
}

/// Chapter checklist (chapters 2 to 6). Steps tick when the app sees the real thing happen; the
/// server re-checks the real rows before it grants the chapter reward.
class ChapterChecklistScreen extends ConsumerStatefulWidget {
  const ChapterChecklistScreen({super.key, required this.chapter});
  final int chapter;

  @override
  ConsumerState<ChapterChecklistScreen> createState() =>
      _ChapterChecklistScreenState();
}

class _ChapterChecklistScreenState
    extends ConsumerState<ChapterChecklistScreen> {
  bool _busy = false;
  String? _message;
  bool _opened = false;

  List<_Step> _steps(
    ProjectionData d, {
    bool expenseLogged = false,
    bool privacyOpened = false,
  }) {
    final ob = d.onboarding;
    switch (widget.chapter) {
      case 4:
        final hasHabit = d.habits.any((h) => h.verified && !h.archived);
        return [
          _Step(
            TutorialStrings.checklistHabitOpen,
            'Quests → Habits',
            ReIconId.quests,
            _opened || hasHabit,
          ),
          _Step(
            TutorialStrings.checklistHabitPick,
            'Sleep data, steps, workouts or mindfulness',
            ReIconId.sleep,
            hasHabit,
          ),
          _Step(
            TutorialStrings.checklistHabitCreate,
            'Choose your days and save',
            ReIconId.calendar,
            hasHabit,
          ),
        ];
      case 2:
        final took = d.latestTrial('pushups') != null;
        return [
          _Step(
            TutorialStrings.checklistTrialOpen,
            'Quests → Trials',
            ReIconId.str,
            _opened || took,
          ),
          _Step(
            TutorialStrings.checklistTrialDo,
            'One minute, camera on the floor',
            ReIconId.target,
            took,
          ),
        ];
      case 3:
        final minMin = d.rule(['training', 'lock_in_min_minutes'], 2);
        final focused = d.focusSessions.any(
          (s) => s.verified && s.actualMin >= minMin,
        );
        return [
          _Step(
            TutorialStrings.checklistFocusOpen,
            'Quests → Focus',
            ReIconId.focus,
            _opened || focused,
          ),
          _Step(
            TutorialStrings.checklistFocusDo,
            'Stay in the app for $minMin minutes',
            ReIconId.sleep,
            focused,
          ),
        ];
      case 5:
        return [
          _Step(
            TutorialStrings.checklistClassPick,
            ob?.targetClassName ?? 'Pick the class you are aiming for',
            ReIconId.target,
            ob?.targetClassId != null,
          ),
        ];
      default:
        return [
          _Step(
            TutorialStrings.checklistTodoAdd,
            'Any category, any size',
            ReIconId.log,
            d.todos.isNotEmpty,
          ),
          // Read from the encrypted file on this phone; nothing about it is ever sent to the server.
          _Step(
            TutorialStrings.checklistExpenseLog,
            'Kept on this phone only',
            ReIconId.treasury,
            expenseLogged,
          ),
          _Step(
            TutorialStrings.checklistPrivacyOpen,
            'Settings → Privacy center',
            ReIconId.target,
            privacyOpened,
          ),
        ];
    }
  }

  Future<void> _act(ProjectionData d) async {
    switch (widget.chapter) {
      case 4:
        setState(() => _opened = true);
        await context.push('/habit/new');
        if (mounted) await ref.read(projectionProvider.notifier).refresh();
      case 2:
        setState(() => _opened = true);
        await context.push('/trials/pushups');
        if (mounted) await ref.read(projectionProvider.notifier).refresh();
      case 3:
        setState(() => _opened = true);
        final mins = d.rule(['training', 'lock_in_min_minutes'], 2).toInt();
        await context.push('/focus?tag=study&minutes=$mins');
        if (mounted) await ref.read(projectionProvider.notifier).refresh();
      case 6:
        if (d.todos.isEmpty) {
          await showAddTodo(context);
        } else if (!(ref
                .read(treasuryProvider)
                .value
                ?.transactions
                .isNotEmpty ??
            false)) {
          await context.push('/treasury/add');
        } else {
          await context.push('/privacy');
          ref.invalidate(privacyOpenedProvider);
        }
      default:
        break;
    }
  }

  Future<void> _pickClass(String id) async {
    try {
      await ref.read(onboardingServiceProvider).setTargetClass(id);
      await ref.read(projectionProvider.notifier).refresh();
    } catch (e) {
      if (mounted)
        setState(
          () => _message = describeError(
            e,
            fallback: 'Could not save your target class.',
          ),
        );
    }
  }

  Future<void> _claim() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final r = await runTraining(ref, 'clear', chapter: widget.chapter);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      context.go('/training/${widget.chapter}/reward');
    } else {
      setState(() => _message = trainingError(r));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final copy = TutorialStrings.chapters[widget.chapter]!;
    if (d == null)
      return const Scaffold(
        backgroundColor: ReColors.darkBase,
        body: Center(child: CircularProgressIndicator()),
      );
    // Only chapter 6 looks at Treasury, so the encrypted file is not opened for the other chapters.
    final expenseLogged = widget.chapter == 6
        ? ref.watch(treasuryProvider).value?.transactions.isNotEmpty ?? false
        : false;
    final privacyOpened = widget.chapter == 6
        ? ref.watch(privacyOpenedProvider).value ?? false
        : false;
    final steps = _steps(
      d,
      expenseLogged: expenseLogged,
      privacyOpened: privacyOpened,
    );
    final doneCount = steps.where((s) => s.done).length;
    final allDone = doneCount == steps.length;
    final ob = d.onboarding;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                _backSquare(context, '/training'),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'CHAPTER ${widget.chapter} · ${copy.title.toUpperCase()}',
                    style: ReText.mono(
                      12,
                      weight: 500,
                      color: ReColors.darkIcon,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              TutorialStrings.checklistNote,
              style: ReText.ui(14, color: ReColors.darkBody, height: 1.5),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ReColors.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        TutorialStrings.checklistTitle,
                        style: ReText.heading(18),
                      ),
                      Text(
                        '$doneCount / ${steps.length}',
                        style: ReText.mono(
                          13,
                          weight: 500,
                          color: ReColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ReProgressBar(
                    value: doneCount / steps.length,
                    height: 6,
                    color: ReColors.success,
                    semanticLabel: 'Checklist progress',
                  ),
                  const SizedBox(height: 12),
                  for (final s in steps) _StepTile(step: s),
                  if (widget.chapter == 5 && ob != null) ...[
                    const SizedBox(height: 4),
                    Text('Classes', style: ReText.ui(13, weight: 600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in ob.classChoices)
                          _ClassChip(
                            label: c.name,
                            selected: ob.targetClassId == c.id,
                            onTap: () => _pickClass(c.id),
                          ),
                      ],
                    ),
                  ],
                  if (!allDone && widget.chapter != 5) ...[
                    const SizedBox(height: 12),
                    ReButton(
                      label: switch (widget.chapter) {
                        2 => 'Take the push-up Trial',
                        3 => 'Start a focus session',
                        4 => 'Create a habit',
                        6 when d.todos.isEmpty => 'Add a to-do',
                        6 when !expenseLogged => 'Log an expense',
                        6 => 'Open the privacy center',
                        _ => 'Add a to-do',
                      },
                      variant: ReButtonVariant.secondary,
                      expand: true,
                      onPressed: () => _act(d),
                    ),
                  ],
                  if (allDone && widget.chapter == 4) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ReColors.accentTintSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        TutorialStrings.checklistHabitDone,
                        style: ReText.ui(
                          13,
                          color: ReColors.accentText,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 10),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _message!,
                        style: ReText.ui(13, color: ReColors.warningText),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ReButton(
                    label: _busy
                        ? 'One moment…'
                        : TutorialStrings.checklistClaim,
                    expand: true,
                    onPressed: allDone && !_busy ? _claim : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step});
  final _Step step;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '${step.name}: ${step.done ? 'done' : 'not done yet'}',
    excludeSemantics: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: step.done ? const Color(0xFFF0FDF4) : ReColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: step.done ? const Color(0xFFBBF7D0) : ReColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: step.done ? ReColors.success : ReColors.surface,
              border: Border.all(
                color: step.done ? ReColors.success : ReColors.borderDashed,
                width: 2,
              ),
            ),
            child: step.done
                ? const Center(
                    child: ReIcon(
                      ReIconId.check,
                      size: 14,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.name, style: ReText.ui(14, weight: 600)),
                Text(step.meta, style: ReText.caption),
              ],
            ),
          ),
          ReIcon(step.icon, size: 18),
        ],
      ),
    ),
  );
}

class _ClassChip extends StatelessWidget {
  const _ClassChip({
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
      borderRadius: BorderRadius.circular(ReRadius.pill),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: ReSpace.touch,
          minWidth: ReSpace.touch,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ReColors.ink : ReColors.surface,
          borderRadius: BorderRadius.circular(ReRadius.pill),
          border: Border.all(color: selected ? ReColors.ink : ReColors.border),
        ),
        child: Text(
          label,
          style: ReText.ui(
            13,
            weight: 600,
            color: selected ? ReColors.surface : ReColors.ink,
          ),
        ),
      ),
    ),
  );
}

/// Chapter reward: what was granted. Rested XP is a saved-up pool; the screen claims no multiplier.
class ChapterRewardScreen extends ConsumerWidget {
  const ChapterRewardScreen({super.key, required this.chapter});
  final int chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(projectionProvider).value;
    final xp = d?.rule(['training', 'rested_xp_per_chapter'], 0).toInt() ?? 0;
    final badge = chapter == 4 ? TutorialStrings.rewardBadge : null;
    final next = d?.chapters
        .where((c) => c.available && !c.resolved && c.n != chapter)
        .firstOrNull;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 28),
          children: [
            Column(
              children: [
                Text(
                  TutorialStrings.rewardCleared(chapter),
                  style: ReText.mono(
                    12,
                    weight: 500,
                    color: const Color(0xFF86EFAC),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1E1E36),
                    border: Border.all(
                      color: const Color(0xFFFBBF24),
                      width: 3,
                    ),
                  ),
                  child: Center(
                    child: ReIcon(
                      chapterIcon(chapter),
                      size: 44,
                      color: ReColors.darkIcon,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  TutorialStrings.chapters[chapter]!.title,
                  style: ReText.heading(28, color: ReColors.darkText),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (xp > 0)
              DarkRow(
                icon: ReIconId.sparkle,
                label: TutorialStrings.rewardRested,
                text: '+$xp saved',
              ),
            if (badge != null)
              DarkRow(icon: ReIconId.award, label: 'Cosmetic', text: badge),
            if (chapter == 4)
              const DarkRow(
                icon: ReIconId.wil,
                label: 'WIL',
                text: 'Now tracking your verified habit',
              ),
            const SizedBox(height: 14),
            if (chapter == 4)
              const FutureYouBubble(text: TutorialStrings.rewardLine),
            const SizedBox(height: 24),
            if (next != null)
              DarkRow(
                icon: chapterIcon(next.n),
                label: 'NEXT',
                text: TutorialStrings.chapters[next.n]!.title,
              ),
            DarkPrimaryButton(
              label: TutorialStrings.rewardBack,
              onPressed: () => context.go('/training'),
            ),
          ],
        ),
      ),
    );
  }
}
