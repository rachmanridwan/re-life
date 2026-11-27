import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/level_up.dart';
import '../../core/cache/projection_models.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';

/// The level-up moment (design: LevelUp). Shown once per level gained, never on the first sync.
Future<void> showLevelUp(
  BuildContext context,
  LevelUp up,
  ProjectionData? data,
) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xCC2A2A30),
    builder: (context) => LevelUpCard(up: up),
  );
}

class LevelUpCard extends StatelessWidget {
  const LevelUpCard({super.key, required this.up});
  final LevelUp up;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ReColors.surface,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: 'Level up',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'LEVEL UP',
                style: ReText.ui(
                  12,
                  weight: 700,
                  color: ReColors.accent,
                ).copyWith(letterSpacing: 1.4),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${up.from}',
                    style: ReText.mono(40, color: const Color(0xFFA1A1AA)),
                  ),
                  const SizedBox(width: 14),
                  const ReIcon(ReIconId.chevron, size: 24),
                  const SizedBox(width: 14),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: ReColors.accent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${up.to}',
                      style: ReText.mono(48, color: ReColors.surface),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                up.nextXp == null
                    ? 'You reached the top level.'
                    : 'Next level at ${formatInt(up.nextXp!)} XP.',
                style: ReText.ui(14, color: ReColors.muted, height: 1.5),
                textAlign: TextAlign.center,
              ),
              if (up.gains.isNotEmpty) ...[
                const SizedBox(height: 18),
                for (final g in up.gains)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: ReColors.paper,
                      borderRadius: BorderRadius.circular(ReRadius.tile),
                    ),
                    child: Row(
                      children: [
                        ReIcon(
                          g.kind == 'attr'
                              ? attrMeta[g.id]!.icon
                              : skillIcon(g.id),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            g.name,
                            style: ReText.ui(14, weight: 600),
                          ),
                        ),
                        Text(
                          g.from,
                          style: ReText.mono(
                            14,
                            weight: 500,
                            color: ReColors.muted,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: ReIcon(
                            ReIconId.chevron,
                            size: 14,
                            color: ReColors.muted,
                          ),
                        ),
                        Text(
                          g.to,
                          style: ReText.mono(14, color: ReColors.successText),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ReButton(
                      label: 'Breakdown',
                      variant: ReButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        final attr = up.gains
                            .where((g) => g.kind == 'attr')
                            .map((g) => g.id)
                            .firstOrNull;
                        Navigator.of(context).pop();
                        if (attr != null) context.push('/attribute/$attr');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ReButton(
                      label: "Let's go",
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
