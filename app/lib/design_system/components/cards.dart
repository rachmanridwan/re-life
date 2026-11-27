import 'package:flutter/material.dart';

import '../re_icon.dart';
import '../tokens.dart';
import 'badges.dart';
import 'progress.dart';

/// White card: radius 20, 1 px border.
class ReCard extends StatelessWidget {
  const ReCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ReColors.surface,
        borderRadius: BorderRadius.circular(ReRadius.card),
        border: Border.all(color: ReColors.border),
      ),
      child: child,
    );
  }
}

/// Whether an attribute is measured against real norms (indigo) or earned
/// from effort and consistency (teal). GAME_DESIGN §5.
enum AttributeKind { measured, earned }

/// Attribute tile: icon + code, big mono number, kind caption.
/// A null [value] shows the "Unrated" state (GAME_DESIGN §5.1).
class AttributeTile extends StatelessWidget {
  const AttributeTile({
    super.key,
    required this.icon,
    required this.code,
    required this.value,
    required this.kind,
    this.width = 110,
    this.note,
    this.noteIsWarning = false,
    this.onTap,
  });

  final ReIconId icon;
  final String code;
  final int? value;
  final AttributeKind kind;
  final double width;

  /// Replaces the "Measured" / "Earned" caption (e.g. "Unrated", "At risk").
  final String? note;
  final bool noteIsWarning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final measured = kind == AttributeKind.measured;
    final bg = measured ? ReColors.accentTintSoft : ReColors.earnedTint;
    final fg = measured ? ReColors.accentText : ReColors.earnedText;
    final caption = note ?? (measured ? 'Measured' : 'Earned');
    return Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: '$code ${value ?? 'unrated'}, $caption',
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(ReRadius.tile),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.tile),
          onTap: onTap,
          child: Container(
            width: width,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ReIcon(icon, size: 16, color: fg),
                    const SizedBox(width: 6),
                    Text(code, style: ReText.ui(12, weight: 600, color: fg)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(value?.toString() ?? '—', style: ReText.mono(22)),
                const SizedBox(height: 6),
                Text(
                  caption,
                  style: ReText.ui(
                    10,
                    weight: noteIsWarning ? 600 : 400,
                    color: noteIsWarning
                        ? ReColors.warningText
                        : ReColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Skill tile: icon, level, name, verified bar.
class SkillTile extends StatelessWidget {
  const SkillTile({
    super.key,
    required this.icon,
    required this.name,
    required this.level,
    required this.verified,
    this.ghost,
    this.width = 110,
    this.onTap,
  });

  final ReIconId icon;
  final String name;
  final int level;
  final double verified;
  final double? ghost;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: '$name level $level',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(ReRadius.tile),
        onTap: onTap,
        child: Container(
          width: width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ReRadius.tile),
            border: Border.all(color: ReColors.track),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ReIcon(icon, size: 18),
                  Text('$level', style: ReText.mono(18)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                name,
                style: ReText.ui(12, color: ReColors.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              ReSkillBar(
                verified: verified,
                ghost: ghost ?? verified,
                height: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quest card: auto-completes from data, so there is no tap-to-complete.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.icon,
    required this.title,
    required this.progress,
    this.caption,
    this.width,
  });

  final ReIconId icon;
  final String title;
  final double progress;
  final String? caption;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final done = progress >= 1;
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ReRadius.row),
        border: Border.all(color: ReColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconWell(icon),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: ReText.ui(15, weight: 600))),
              if (done) const ReBadge('Done · +XP', tone: ReBadgeTone.done),
            ],
          ),
          const SizedBox(height: 8),
          ReProgressBar(
            value: progress,
            height: 6,
            color: done ? ReColors.success : ReColors.accent,
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(caption!, style: ReText.caption),
          ],
        ],
      ),
    );
  }
}

/// Activity-log row: icon, title, subtitle, signed XP. Optional tier badge.
class EventRow extends StatelessWidget {
  const EventRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.xp,
    this.badge,
    this.badgeTone = ReBadgeTone.sensor,
  });

  final ReIconId icon;
  final String title;
  final String subtitle;
  final int xp;
  final String? badge;
  final ReBadgeTone badgeTone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _IconWell(icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ReText.ui(14, weight: 500)),
                const SizedBox(height: 2),
                Text(subtitle, style: ReText.caption),
              ],
            ),
          ),
          if (badge != null) ...[
            ReBadge(badge!, tone: badgeTone),
            const SizedBox(width: 8),
          ],
          Text('${xp >= 0 ? '+' : ''}$xp', style: ReText.mono(13)),
        ],
      ),
    );
  }
}

class _IconWell extends StatelessWidget {
  const _IconWell(this.icon);
  final ReIconId icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: ReColors.paper,
      borderRadius: BorderRadius.circular(10),
    ),
    alignment: Alignment.center,
    child: ReIcon(icon, size: 18),
  );
}
