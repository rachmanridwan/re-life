import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// "Prologue · Step n of 5" with the five-segment bar.
class PrologueProgress extends StatelessWidget {
  const PrologueProgress({super.key, required this.step, this.total = 5});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Prologue, step $step of $total',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Prologue', style: ReText.ui(12, color: ReColors.darkMuted)),
              Text(
                'Step $step of $total',
                style: ReText.ui(12, color: ReColors.darkMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step
                          ? ReColors.darkText
                          : ReColors.darkBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < total) const SizedBox(width: 4),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A source row on the Equip gear screen. [onPressed] null = not actionable (equipped or soon).
class GearRow extends StatelessWidget {
  const GearRow({
    super.key,
    required this.icon,
    required this.name,
    required this.meta,
    required this.buttonLabel,
    required this.on,
    required this.onPressed,
  });

  final ReIconId icon;
  final String name;
  final String meta;
  final String buttonLabel;
  final bool on;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // One spoken item for the whole row ("Apple Health. Steps, workouts, sleep. Connect"), not the name, the
    // description and the button read separately, and the whole row is the touch target.
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: '$name. $meta. $buttonLabel',
      onTap: onPressed,
      excludeSemantics: true,
      child: _row(),
    );
  }

  Widget _row() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReColors.darkRaised,
        borderRadius: BorderRadius.circular(ReRadius.row),
        border: Border.all(
          color: on ? ReColors.darkBorderActive : ReColors.darkBorderSoft,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ReColors.darkHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: ReIcon(icon, size: 20, color: ReColors.darkIcon),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: ReText.ui(14, weight: 600, color: ReColors.darkText),
                ),
                const SizedBox(height: 3),
                Text(meta, style: ReText.ui(12, color: ReColors.darkMuted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: on
                ? ReColors.successTint
                : (onPressed == null ? ReColors.darkHigh : ReColors.paper),
            borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
            child: InkWell(
              borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              onTap: onPressed,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 84),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (on) ...[
                      const ReIcon(
                        ReIconId.check,
                        size: 14,
                        color: ReColors.successText,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      buttonLabel,
                      style: ReText.ui(
                        13,
                        weight: 600,
                        color: on
                            ? ReColors.successText
                            : (onPressed == null
                                  ? ReColors.darkMuted
                                  : ReColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyNote extends StatelessWidget {
  const PrivacyNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ReColors.darkInfo,
        borderRadius: BorderRadius.circular(ReRadius.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReIcon(ReIconId.shield, size: 18, color: ReColors.darkIcon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: ReText.ui(12, color: ReColors.darkBody, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Light-filled primary button for dark screens (52 high, radius 16).
class DarkPrimaryButton extends StatelessWidget {
  const DarkPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: enabled ? ReColors.darkText : ReColors.darkHigh,
        borderRadius: BorderRadius.circular(ReRadius.button),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.button),
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            child: Text(
              label,
              style: ReText.ui(
                16,
                weight: 600,
                color: enabled ? ReColors.ink : ReColors.darkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Future You" speech bubble: a generic older self at level 99 (DECISIONS O5).
class FutureYouBubble extends StatelessWidget {
  const FutureYouBubble({super.key, required this.text, this.compact = false});
  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: compact ? 40 : 44,
          height: compact ? 40 : 44,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E36),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ReColors.accent, width: 2),
          ),
          alignment: Alignment.center,
          child: Text('99', style: ReText.mono(11, color: ReColors.darkIcon)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: ReColors.darkRaised,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Future You',
                  style: ReText.ui(12, weight: 600, color: ReColors.darkMuted),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: ReText.ui(15, color: ReColors.darkText, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
