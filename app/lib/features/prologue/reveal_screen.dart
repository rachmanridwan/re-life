import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import 'prologue_widgets.dart';

/// Prologue step 4: the stat reveal. "??" only when BOTH halves of an attribute are empty
/// (GAME_DESIGN §5.1); otherwise the number with an "Unrated" note.
class RevealScreen extends ConsumerStatefulWidget {
  const RevealScreen({super.key});

  @override
  ConsumerState<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends ConsumerState<RevealScreen> {
  @override
  void initState() {
    super.initState();
    // The import just finished: make sure the numbers on screen are the server's latest.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(projectionProvider.notifier).refresh(),
    );
  }

  static const _order = ['AGI', 'VIT', 'DEX', 'INT', 'STR', 'WIL'];

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final c = d?.character;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const PrologueProgress(step: 4),
            const SizedBox(height: 18),
            Text(
              TutorialStrings.revealTitle,
              style: ReText.heading(
                30,
                color: ReColors.darkText,
              ).copyWith(height: 1.1),
            ),
            const SizedBox(height: 6),
            Text(
              c == null || c.totalXp <= 0
                  ? TutorialStrings.revealEmptyBody
                  : TutorialStrings.revealBody(c.level, formatInt(c.totalXp)),
              style: ReText.ui(14, color: ReColors.darkMuted, height: 1.5),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, box) {
                final w = (box.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final code in _order)
                      _StatCard(
                        width: w,
                        code: code,
                        snapshot: d?.latest(code),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ReColors.darkRaised,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ReColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: ReIcon(
                        ReIconId.star,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TutorialStrings.revealUnratedTitle,
                          style: ReText.ui(
                            14,
                            weight: 600,
                            color: ReColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          TutorialStrings.revealUnratedBody,
                          style: ReText.ui(12, color: ReColors.darkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            DarkPrimaryButton(
              label: TutorialStrings.revealContinue,
              onPressed: () => context.go('/prologue-complete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.code,
    required this.snapshot,
  });
  final double width;
  final String code;
  final AttrSnapshot? snapshot;

  bool get _bothEmpty {
    final s = snapshot;
    if (s == null) return true;
    if (code == 'WIL') return s.unrated;
    return (s.effort ?? 0) == 0 && (s.capability ?? 0) == 0 && s.raw == 0;
  }

  String get _note {
    final s = snapshot;
    if (s == null || _bothEmpty)
      return code == 'WIL'
          ? 'Unrated · set a verified habit'
          : 'Nothing to count yet';
    if (s.unrated && attrMeta[code]!.kind == AttributeKind.measured)
      return 'Unrated · needs a Trial or a wearable';
    return switch (code) {
      'AGI' || 'STR' || 'VIT' => 'From your recent activity',
      'WIL' => 'Habits and sleep rhythm',
      _ => 'Effort and consistency',
    };
  }

  @override
  Widget build(BuildContext context) {
    final m = attrMeta[code]!;
    final off = _bothEmpty;
    return Semantics(
      container: true,
      label: '$code ${off ? 'unrated' : displayAttr(snapshot!.shown)}. $_note',
      excludeSemantics: true,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: off ? Colors.transparent : ReColors.darkRaised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: off ? ReColors.darkBorder : ReColors.darkBorderSoft,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ReIcon(
                  m.icon,
                  size: 16,
                  color: off ? const Color(0xFF71717A) : ReColors.darkIcon,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    code,
                    style: ReText.ui(12, weight: 600, color: ReColors.darkBody),
                  ),
                ),
                Flexible(
                  child: Text(
                    m.kind == AttributeKind.measured ? 'measured' : 'earned',
                    style: ReText.ui(10, color: ReColors.darkMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              off ? '??' : '${displayAttr(snapshot!.shown)}',
              style: ReText.mono(
                30,
                color: off ? const Color(0xFF71717A) : ReColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _note,
              style: ReText.ui(11, color: ReColors.darkMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
