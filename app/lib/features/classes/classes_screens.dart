import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/progress_strings.dart';
import '../shared_widgets.dart';
import 'class_logic.dart';

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/');

/// Every class by family, with what you hold and what a class asks for next.
class ClassesScreen extends ConsumerWidget {
  const ClassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(projectionProvider).value;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(title: 'Classes', onBack: () => _back(context)),
            const SizedBox(height: 12),
            if (d == null || classCatalog(d).isEmpty)
              const StatePanel(
                icon: ReIconId.target,
                title: 'No classes yet',
                body:
                    'Classes grow out of your verified skills. They appear as your data comes in.',
              )
            else ...[
              _MainCard(d: d),
              const SizedBox(height: 12),
              for (final family in _families(d)) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                  child: Text(family.$1, style: ReText.heading(16)),
                ),
                for (final c in family.$2) _ClassRow(d: d, c: c),
              ],
              const SizedBox(height: 8),
              Text(ProgressStrings.classesNote, style: ReText.caption),
            ],
          ],
        ),
      ),
    );
  }

  static List<(String, List<ClassDefn>)> _families(ProjectionData d) {
    final out = <String, List<ClassDefn>>{};
    for (final c in classCatalog(d)) {
      (out[c.familyName] ??= []).add(c);
    }
    return [for (final e in out.entries) (e.key, e.value)];
  }
}

class _MainCard extends StatelessWidget {
  const _MainCard({required this.d});
  final ProjectionData d;

  @override
  Widget build(BuildContext context) {
    final id = mainClassId(d);
    final cat = classCatalog(d);
    final c = id == null ? null : cat.firstWhere((x) => x.id == id);
    final s = id == null ? null : stateOf(d, id);
    final target = d.onboarding?.targetClassName;
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MAIN CLASS',
            style: ReText.mono(11, weight: 500, color: ReColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            c == null ? 'None yet' : '${c.name} · ${rankName(d, s!)}',
            style: ReText.heading(24),
          ),
          const SizedBox(height: 4),
          Text(
            c == null
                ? ProgressStrings.noMainClass
                : d.onboarding?.mainClassId == id
                ? ProgressStrings.mainPicked
                : ProgressStrings.mainAuto,
            style: ReText.ui(13, color: ReColors.muted, height: 1.4),
          ),
          if (target != null) ...[
            const SizedBox(height: 10),
            ReChip(
              'Aiming for $target',
              icon: ReIconId.target,
              style: ReChipStyle.dashed,
            ),
          ],
        ],
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.d, required this.c});
  final ProjectionData d;
  final ClassDefn c;

  @override
  Widget build(BuildContext context) {
    final s = stateOf(d, c.id);
    final earned = s?.earned ?? false;
    final dormant = s?.dormant ?? false;
    final plan = planFor(d, c);
    final status = !earned
        ? 'Not earned · ${plan.missing} ${plan.missing == 1 ? 'requirement' : 'requirements'} to go'
        : dormant
        ? 'Dormant since ${s!.dormantSince}'
        : plan.maxed
        ? 'Top rank'
        : 'Next: ${plan.next} · ${plan.missing} to go';
    return Semantics(
      button: true,
      label:
          '${c.name}, ${earned ? rankName(d, s!) : 'not earned'}${dormant ? ', dormant' : ''}. $status',
      excludeSemantics: true,
      onTap: () => context.push('/class/${c.id}'),
      child: Opacity(
        opacity: earned && !dormant ? 1 : 0.62,
        child: InkWell(
          onTap: () => context.push('/class/${c.id}'),
          borderRadius: BorderRadius.circular(ReRadius.card),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: ReColors.surface,
              borderRadius: BorderRadius.circular(ReRadius.card),
              border: Border.all(color: ReColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, style: ReText.ui(15, weight: 600)),
                      const SizedBox(height: 2),
                      Text(status, style: ReText.ui(12, color: ReColors.muted)),
                    ],
                  ),
                ),
                if (earned)
                  ReBadge(
                    dormant ? 'Dormant' : rankName(d, s!),
                    tone: dormant ? ReBadgeTone.self : ReBadgeTone.done,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One class: its rank ladder, the build planner for the next step, and its history.
class ClassDetailScreen extends ConsumerStatefulWidget {
  const ClassDetailScreen({super.key, required this.classId});
  final String classId;

  @override
  ConsumerState<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends ConsumerState<ClassDetailScreen> {
  String? _message;
  bool _busy = false;

  Future<void> _run(Future<void> Function() job, String done) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await job();
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted) setState(() => _message = done);
    } catch (e) {
      if (mounted)
        setState(
          () => _message = describeError(
            e,
            fallback: 'Could not save. Try again.',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final c = d == null
        ? null
        : classCatalog(d).where((x) => x.id == widget.classId).firstOrNull;
    if (d == null || c == null) {
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DetailHeader(title: 'Class', onBack: () => _back(context)),
            ],
          ),
        ),
      );
    }
    final s = stateOf(d, c.id);
    final plan = planFor(d, c);
    final earned = s?.earned ?? false;
    final isMain = mainClassId(d) == c.id;
    final target = d.onboarding?.targetClassId == c.id;
    final reqs = c.skill == null ? const <RankReq>[] : rankReqs(d);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(title: c.name, onBack: () => _back(context)),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${c.familyName.toUpperCase()}${c.skill == null ? '' : ' · ${d.skillInfo(c.skill!).name}'}',
                    style: ReText.mono(11, weight: 500, color: ReColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    earned ? rankName(d, s!) : 'Not earned yet',
                    style: ReText.heading(26),
                  ),
                  if (s?.dormant ?? false) ...[
                    const SizedBox(height: 6),
                    Text(
                      ProgressStrings.dormantExplain(s!.dormantSince ?? ''),
                      style: ReText.ui(
                        13,
                        color: ReColors.warningText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (plan.wake.isNotEmpty) ...[
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('To wake this class', style: ReText.heading(16)),
                    const SizedBox(height: 4),
                    Text(ProgressStrings.wakeNote, style: ReText.caption),
                    const SizedBox(height: 10),
                    for (final g in plan.wake) _GapRow(g: g),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.maxed ? 'Requirements' : 'Next: ${plan.next}',
                    style: ReText.heading(16),
                  ),
                  const SizedBox(height: 4),
                  Text(ProgressStrings.plannerNote, style: ReText.caption),
                  const SizedBox(height: 10),
                  if (plan.gaps.isEmpty)
                    Text(
                      ProgressStrings.topRank,
                      style: ReText.ui(13, color: ReColors.muted),
                    ),
                  for (final g in plan.gaps) _GapRow(g: g),
                ],
              ),
            ),
            if (reqs.isNotEmpty) ...[
              const SizedBox(height: 12),
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ranks', style: ReText.heading(16)),
                    const SizedBox(height: 8),
                    for (var i = 0; i < reqs.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            ReIcon(
                              (s?.rank ?? 0) > i
                                  ? ReIconId.check
                                  : ReIconId.target,
                              size: 16,
                              color: (s?.rank ?? 0) > i
                                  ? ReColors.success
                                  : ReColors.subtle,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reqs[i].name,
                                style: ReText.ui(
                                  14,
                                  weight: (s?.rank ?? 0) == i + 1 ? 700 : 500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                ProgressStrings.rankReq(
                                  reqs[i],
                                  d.skillInfo(c.skill!).name,
                                ),
                                style: ReText.ui(11, color: ReColors.muted),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if ((s?.history ?? const []).isNotEmpty) ...[
              const SizedBox(height: 12),
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('History', style: ReText.heading(16)),
                    const SizedBox(height: 8),
                    for (final h in s!.history.reversed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '${h.date} · ${ProgressStrings.classEvent(h.event)}${c.skill != null && h.rank > 0 && h.rank <= rankReqs(d).length ? ' (${rankReqs(d)[h.rank - 1].name})' : ''}',
                          style: ReText.ui(13, color: ReColors.muted),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (earned)
              ReButton(
                label: isMain
                    ? 'This is your main class'
                    : 'Make this my main class',
                expand: true,
                onPressed: _busy || isMain
                    ? null
                    : () => _run(
                        () => ref
                            .read(characterServiceProvider)
                            .setMainClass(c.id),
                        'Main class saved.',
                      ),
              ),
            if (earned) const SizedBox(height: 8),
            ReButton(
              label: target
                  ? 'You are aiming for this class'
                  : 'Aim for this class',
              variant: ReButtonVariant.secondary,
              expand: true,
              onPressed: _busy || target
                  ? null
                  : () => _run(
                      () => ref
                          .read(onboardingServiceProvider)
                          .setTargetClass(c.id),
                      'Target class saved.',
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
          ],
        ),
      ),
    );
  }
}

class _GapRow extends StatelessWidget {
  const _GapRow({required this.g});
  final Gap g;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label:
        '${g.label}: ${g.have} of ${g.need}${g.suffix}, ${g.met ? 'met' : 'not met'}',
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ReIcon(
            g.met ? ReIconId.check : ReIconId.target,
            size: 18,
            color: g.met ? ReColors.success : ReColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(g.label, style: ReText.ui(14))),
          Text(
            '${g.have} / ${g.need}',
            style: ReText.mono(
              13,
              color: g.met ? ReColors.successText : ReColors.warningText,
            ),
          ),
        ],
      ),
    ),
  );
}
