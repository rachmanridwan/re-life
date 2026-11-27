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
          Semantics(
            button: true,
            enabled: onPressed != null,
            label: '$name: $buttonLabel',
            onTap: onPressed,
            excludeSemantics: true,
            child: Material(
              color: on
                  ? ReColors.successTint
                  : (onPressed == null ? ReColors.darkHigh : ReColors.paper),
              borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              child: InkWell(
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
                onTap: onPressed,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 84,
                  ),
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
