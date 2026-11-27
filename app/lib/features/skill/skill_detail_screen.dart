import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../log/log_models.dart' show cacheDays;
import '../shared_widgets.dart';

class SkillDetailScreen extends ConsumerWidget {
  const SkillDetailScreen({super.key, required this.skillId});
  final String skillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(projectionProvider).value;
    final loading = ref.watch(projectionProvider).isLoading;
    final skill = data?.skills[skillId];

    Widget body;
    if (data == null) {
      body = loading
          ? const SkeletonCards()
          : const StatePanel(
              icon: ReIconId.cloud,
              title: 'No data on this device',
              body: 'Open the Status tab while online to load your skills.',
            );
    } else if (skill == null) {
      body = const StatePanel(
        icon: ReIconId.chart,
        title: 'No XP yet',
        body: 'This skill appears after your first activity in it.',
      );
    } else {
      body = _Content(data: data, skill: skill, now: DateTime.now());
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: 'Skill',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.data, required this.skill, required this.now});
  final ProjectionData data;
  final SkillState skill;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _header(),
        const SizedBox(height: 12),
        _chart(),
        const SizedBox(height: 12),
        _sources(),
        const SizedBox(height: 12),
        _milestones(),
      ],
    );
  }

  Widget _header() {
    final info = data.skillInfo(skill.skillId);
    final weights = data.weightsOf(skill.skillId).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: ReColors.ink,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: ReIcon(
                    skillIcon(skill.skillId),
                    size: 28,
                    color: ReColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.name, style: ReText.heading(22)),
                    const SizedBox(height: 2),
                    Text(
                      'Lifetime · never decays',
                      style: ReText.ui(13, color: ReColors.muted),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    'LV',
                    style: ReText.ui(11, weight: 600, color: ReColors.muted),
                  ),
                  Text('${skill.level}', style: ReText.mono(30)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ReSkillBar(
            verified: skill.progress,
            ghost: skill.ghostProgress,
            height: 8,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                skill.nextXp == null ? 'Max level' : 'To Lv ${skill.level + 1}',
                style: ReText.caption,
              ),
              Text(
                skill.xpLeft == null
                    ? ''
                    : '${formatInt(skill.xpLeft!)} XP left',
                style: ReText.mono(12, weight: 500, color: ReColors.muted),
              ),
            ],
          ),
          if (weights.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in weights)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: attrMeta[w.key]?.kind == AttributeKind.measured
                          ? ReColors.accentTint
                          : ReColors.earnedTint,
                      borderRadius: BorderRadius.circular(ReRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ReIcon(
                          attrMeta[w.key]!.icon,
                          size: 14,
                          color: attrMeta[w.key]!.kind == AttributeKind.measured
                              ? ReColors.accentText
                              : ReColors.earnedText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${w.key} ${(w.value * 100).round()}%',
                          style: ReText.ui(
                            12,
                            weight: 600,
                            color:
                                attrMeta[w.key]!.kind == AttributeKind.measured
                                ? ReColors.accentText
                                : ReColors.earnedText,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// XP awarded per local day for this skill, last 14 days.
  List<double> _last14() {
    final byDay = <String, double>{};
    for (final l in data.ledger.where((l) => l.skillId == skill.skillId)) {
      byDay[l.day] = (byDay[l.day] ?? 0) + l.awardedXp;
    }
    return [
      for (var i = 13; i >= 0; i--)
        byDay['${DateTime(now.year, now.month, now.day - i).year}-${twoDigits(DateTime(now.year, now.month, now.day - i).month)}-${twoDigits(DateTime(now.year, now.month, now.day - i).day)}'] ??
            0,
    ];
  }

  Widget _chart() {
    final v = _last14();
    final max = v.fold<double>(0, (a, b) => a > b ? a : b);
    final total = v.fold<double>(0, (a, b) => a + b);
    final full = data.rule(['soft_cap_per_skill_per_day', 'full'], 90).toInt();
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Last 14 days', style: ReText.heading(16)),
              Text(
                '${signed(total)} XP',
                style: ReText.mono(12, weight: 500, color: ReColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'XP per day for the last 14 days, total ${formatInt(total)}',
            excludeSemantics: true,
            child: SizedBox(
              height: 90,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < v.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: FractionallySizedBox(
                        heightFactor: max == 0
                            ? 0.04
                            : (v[i] / max).clamp(0.04, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: v[i] > 0 ? ReColors.ink : ReColors.track,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Each skill earns full XP for its first $full XP a day; beyond that, extra effort counts for less.',
            style: ReText.caption,
          ),
        ],
      ),
    );
  }

  Widget _sources() {
    final groups = <String, int>{};
    for (final e in data.events.where(
      (e) => !e.merged && e.activity == skill.skillId,
    )) {
      final key =
          '${e.tier == 'C' ? 'self' : (e.sourceKind ?? 'healthkit')}|${e.tier}';
      groups[key] = (groups[key] ?? 0) + 1;
    }
    final names = {
      'healthkit': 'Apple Health',
      'github': 'GitHub',
      'wakatime': 'WakaTime',
      'strava': 'Strava',
      'self': 'Typed in manually',
    };
    final icons = {
      'healthkit': ReIconId.heart,
      'github': ReIconId.git,
      'wakatime': ReIconId.timer,
      'strava': ReIconId.cycling,
      'self': ReIconId.user,
    };
    final entries = groups.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sources', style: ReText.heading(16)),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Text(
              'No activity in the last $cacheDays days.',
              style: ReText.caption,
            ),
          for (final g in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  ReIcon(icons[g.key.split('|')[0]] ?? ReIconId.star, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${names[g.key.split('|')[0]] ?? g.key.split('|')[0]} · ${g.value} ${g.value == 1 ? 'entry' : 'entries'}',
                      style: ReText.ui(14),
                    ),
                  ),
                  ReBadge(
                    switch (g.key.split('|')[1]) {
                      'S' => 'Sensor',
                      'A' => 'Platform',
                      'B' => 'Proof · in review',
                      _ => 'Self',
                    },
                    tone: switch (g.key.split('|')[1]) {
                      'B' => ReBadgeTone.proofInReview,
                      'C' => ReBadgeTone.self,
                      _ => ReBadgeTone.sensor,
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static const _levels = [10, 30, 50, 75, 99];

  Widget _milestones() {
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Milestones', style: ReText.heading(16)),
          const SizedBox(height: 10),
          for (final l in _levels)
            Container(
              constraints: const BoxConstraints(minHeight: ReSpace.touch),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: skill.level >= l
                          ? ReColors.successTint
                          : ReColors.paper,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: ReIcon(
                        skill.level >= l ? ReIconId.check : ReIconId.lock,
                        size: 16,
                        color: skill.level >= l
                            ? ReColors.successText
                            : ReColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Lv $l', style: ReText.ui(14, weight: 500)),
                        Text(
                          skill.level >= l
                              ? 'Reached'
                              : '${formatInt(skillXpForLevel(data, l) - skill.totalXp)} XP to go',
                          style: ReText.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
