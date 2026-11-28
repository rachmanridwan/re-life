import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/progress_strings.dart';
import '../shared_widgets.dart';

/// Display name of a title cosmetic id ("title:ms_skill_10" -> the achievement's name).
String titleName(ProjectionData d, String id) {
  final key = id.startsWith('title:') ? id.substring(6) : id;
  if (key == 'prologue_complete') return 'Prologue Complete';
  for (final a in d.achievementCatalog) {
    if (a.id == key) return a.name;
  }
  return key.replaceAll('_', ' ');
}

/// Titles the person has unlocked, in the order of the catalog.
List<String> unlockedTitles(ProjectionData d) => [
  for (final e in d.cosmetics.entries)
    if (e.value == 'title') e.key,
]..sort((a, b) => titleName(d, a).compareTo(titleName(d, b)));

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  String? _message;

  Future<void> _pick(String? id) async {
    try {
      await ref.read(characterServiceProvider).setDisplayedTitle(id);
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted)
        setState(
          () => _message = id == null ? 'Title removed.' : 'Title saved.',
        );
    } catch (e) {
      if (mounted)
        setState(
          () => _message = describeError(
            e,
            fallback: 'Could not save the title.',
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final catalog = d?.achievementCatalog ?? const [];
    final byKind = <String, List<AchievementInfo>>{};
    for (final a in catalog) {
      (byKind[a.kind] ??= []).add(a);
    }
    const order = [
      'milestone',
      'standard',
      'consistency',
      'trial',
      'tutorial',
      'hidden',
    ];
    final kinds = [
      ...order.where(byKind.containsKey),
      ...byKind.keys.where((k) => !order.contains(k)),
    ];
    final unlockedCount = d == null
        ? 0
        : catalog.where((a) => d.unlocked.containsKey(a.id)).length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: ProgressStrings.achievementsTitle,
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            const SizedBox(height: 12),
            if (d == null || catalog.isEmpty)
              const StatePanel(
                icon: ReIconId.sparkle,
                title: 'Nothing to show yet',
                body:
                    'Achievements load with your character. Pull to sync from the Status screen.',
              )
            else ...[
              ReCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$unlockedCount of ${catalog.where((a) => a.available).length} unlocked',
                      style: ReText.heading(18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ProgressStrings.achievementsNote,
                      style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text('Displayed title', style: ReText.ui(13, weight: 600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _TitleChip(
                          label: ProgressStrings.titleNone,
                          selected: d.onboarding?.displayedTitle == null,
                          onTap: () => _pick(null),
                        ),
                        for (final t in unlockedTitles(d))
                          _TitleChip(
                            label: titleName(d, t),
                            selected: d.onboarding?.displayedTitle == t,
                            onTap: () => _pick(t),
                          ),
                      ],
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 8),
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
              for (final k in kinds) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                  child: Text(
                    k[0].toUpperCase() + k.substring(1),
                    style: ReText.heading(16),
                  ),
                ),
                for (final a in byKind[k]!) _AchievementTile(d: d, a: a),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TitleChip extends StatelessWidget {
  const _TitleChip({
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
    label: 'Title: $label',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ReColors.ink : ReColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? ReColors.ink : ReColors.borderStrong,
          ),
        ),
        child: Text(
          label,
          style: ReText.ui(
            13,
            weight: 500,
            color: selected ? Colors.white : ReColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.d, required this.a});
  final ProjectionData d;
  final AchievementInfo a;

  @override
  Widget build(BuildContext context) {
    final on = d.unlocked[a.id];
    final secret = a.hidden && on == null;
    final name = secret ? ProgressStrings.hiddenName : a.name;
    final body = secret ? ProgressStrings.hiddenHint : a.description;
    final status = on != null
        ? 'Unlocked $on'
        : !a.available
        ? ProgressStrings.unavailable
        : 'Locked';
    return Semantics(
      container: true,
      label: '$name. $body. $status',
      excludeSemantics: true,
      child: Opacity(
        opacity: on != null ? 1 : 0.6,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: ReColors.surface,
            borderRadius: BorderRadius.circular(ReRadius.card),
            border: Border.all(
              color: on != null ? ReColors.earned : ReColors.border,
            ),
          ),
          child: Row(
            children: [
              ReIcon(
                on != null ? ReIconId.sparkle : ReIconId.target,
                size: 20,
                color: on != null ? ReColors.earned : ReColors.subtle,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: ReText.ui(14, weight: 600)),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: ReText.ui(12, color: ReColors.muted, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                status,
                style: ReText.ui(
                  11,
                  color: on != null ? ReColors.earnedText : ReColors.subtle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
