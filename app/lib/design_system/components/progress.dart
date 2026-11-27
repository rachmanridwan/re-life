import 'package:flutter/material.dart';

import '../tokens.dart';

/// Generic horizontal bar: [value] is 0..1.
class ReProgressBar extends StatelessWidget {
  const ReProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color = ReColors.accent,
    this.semanticLabel,
  });

  final double value;
  final double height;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ReRadius.pill),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: ReColors.track)),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: ColoredBox(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Character XP bar: 8 px accent.
class ReXpBar extends StatelessWidget {
  const ReXpBar({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) =>
      ReProgressBar(value: value, semanticLabel: 'XP progress');
}

/// Skill bar: black = verified XP, grey = self-logged (ghost). Ghost never
/// counts toward stats (GAME_DESIGN §1); [ghost] is the verified + self total.
class ReSkillBar extends StatelessWidget {
  const ReSkillBar({
    super.key,
    required this.verified,
    required this.ghost,
    this.height = 6,
  });

  final double verified;
  final double ghost;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = verified.clamp(0.0, 1.0);
    final g = ghost.clamp(v, 1.0);
    return Semantics(
      label: 'Skill progress',
      value:
          'verified ${(v * 100).round()}%, with self-logged ${(g * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ReRadius.pill),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: ReColors.track)),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: g,
                  child: const ColoredBox(color: ReColors.borderStrong),
                ),
              ),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: const ColoredBox(color: ReColors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
