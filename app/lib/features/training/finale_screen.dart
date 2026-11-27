import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import '../prologue/prologue_widgets.dart';

/// Training complete: placement computed from the history plus what was done in Training. The
/// "before" values are the ones the server stored when Training started, so a restart or a replay
/// shows the same table.
class FinaleScreen extends ConsumerWidget {
  const FinaleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(projectionProvider).value;
    final before = d?.onboarding?.trainingBefore ?? const <String, double>{};
    final playable = d?.chapters.where((c) => c.available).toList() ?? const [];
    final cleared = playable.where((c) => c.resolved).length;
    final level = d?.character?.level ?? 1;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
          children: [
            Text(
              TutorialStrings.finaleTag(cleared, playable.length),
              style: ReText.mono(
                12,
                weight: 500,
                color: const Color(0xFFFBBF24),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              TutorialStrings.finaleTitle(
                d?.onboarding?.targetClassName,
                level,
              ),
              style: ReText.heading(
                30,
                color: ReColors.darkText,
              ).copyWith(height: 1.1),
            ),
            const SizedBox(height: 6),
            Text(
              TutorialStrings.finaleSub,
              style: ReText.ui(13, color: ReColors.darkMuted),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ReColors.darkRaised,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const _Row(
                    cells: ['Attribute', 'Before', 'Now', 'Change'],
                    header: true,
                  ),
                  for (final code in attrOrder) _attrRow(d, before, code),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const FutureYouBubble(text: TutorialStrings.finaleFutureYou),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ReColors.darkBorderActive),
              ),
              child: Row(
                children: [
                  const ReIcon(
                    ReIconId.trophy,
                    size: 20,
                    color: ReColors.darkIcon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TutorialStrings.finaleReward,
                          style: ReText.ui(
                            14,
                            weight: 600,
                            color: ReColors.darkText,
                          ),
                        ),
                        Text(
                          TutorialStrings.finaleRewardMeta,
                          style: ReText.ui(12, color: ReColors.darkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            DarkPrimaryButton(
              label: TutorialStrings.finaleStart,
              onPressed: () => context.go('/'),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                TutorialStrings.finaleReplay,
                style: ReText.ui(12, color: ReColors.darkMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attrRow(dynamic d, Map<String, double> before, String code) {
    final now = d?.latest(code);
    final nowV = now == null ? null : displayAttr(now.shown);
    final b = before[code];
    final bV = b == null ? null : displayAttr(b);
    final rated = now != null && !now.unrated;
    String change;
    var color = ReColors.darkMuted;
    if (nowV == null) {
      change = '–';
    } else if (bV == null ||
        (bV == 0 &&
            nowV > 0 &&
            (attrMeta[code]!.kind == AttributeKind.measured) &&
            rated &&
            b == 0)) {
      change = nowV > 0 ? 'new' : '0';
      color = const Color(0xFFFBBF24);
    } else {
      final delta = nowV - bV;
      change = delta == 0 ? '0' : signed(delta);
      if (delta > 0) color = const Color(0xFF86EFAC);
    }
    return _Row(
      cells: [
        code,
        bV == null ? '??' : '$bV',
        nowV == null ? '??' : '$nowV',
        change,
      ],
      accent: color,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.cells,
    this.header = false,
    this.accent = ReColors.darkMuted,
  });
  final List<String> cells;
  final bool header;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    TextStyle s(int i) => header
        ? ReText.ui(11, weight: 600, color: ReColors.darkMuted)
        : (i == 0
              ? ReText.ui(14, weight: 600, color: ReColors.darkText)
              : (i == 2
                    ? ReText.mono(14, color: ReColors.darkText)
                    : (i == 3
                          ? ReText.mono(13, weight: 500, color: accent)
                          : ReText.mono(
                              14,
                              weight: 500,
                              color: ReColors.darkMuted,
                            ))));
    return Container(
      constraints: BoxConstraints(minHeight: header ? 28 : 40),
      decoration: header
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: ReColors.darkHigh)),
            ),
      child: Row(
        children: [
          Expanded(flex: 14, child: Text(cells[0], style: s(0))),
          for (var i = 1; i < 4; i++)
            Expanded(
              flex: 10,
              child: Text(cells[i], textAlign: TextAlign.right, style: s(i)),
            ),
        ],
      ),
    );
  }
}
