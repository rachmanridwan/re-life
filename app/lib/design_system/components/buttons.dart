import 'package:flutter/material.dart';

import '../re_icon.dart';
import '../tokens.dart';

enum ReButtonVariant { primary, secondary, tonal }

/// Primary (ink), secondary (outlined) and tonal (accent tint) buttons.
/// Passing a null [onPressed] renders the disabled state.
class ReButton extends StatelessWidget {
  const ReButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ReButtonVariant.primary,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ReButtonVariant variant;
  final ReIconId? icon;

  /// Fill the available width (the primary action at the bottom of a screen).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final tonal = variant == ReButtonVariant.tonal;

    final Color bg;
    final Color fg;
    BorderSide side = BorderSide.none;
    if (!enabled) {
      bg = ReColors.track;
      fg = ReColors.subtle;
    } else {
      switch (variant) {
        case ReButtonVariant.primary:
          bg = ReColors.ink;
          fg = ReColors.surface;
        case ReButtonVariant.secondary:
          bg = ReColors.surface;
          fg = ReColors.ink;
          side = const BorderSide(color: ReColors.borderStrong);
        case ReButtonVariant.tonal:
          bg = ReColors.accentTintSoft;
          fg = ReColors.accentText;
      }
    }

    final radius = tonal ? ReRadius.buttonSmall : ReRadius.button;
    final style = ReText.ui(tonal ? 13 : 15, weight: 600, color: fg);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tonal ? ReSpace.touch : 52),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tonal ? 16 : 22,
                vertical: 8,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    ReIcon(icon!, size: 16, color: fg),
                    const SizedBox(width: 6),
                  ],
                  // Flexible, so a long label wraps at large text sizes instead of overflowing.
                  Flexible(
                    child: Text(
                      label,
                      style: style,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 44×44 icon-only button. [semanticLabel] is required (VoiceOver).
class ReIconButton extends StatelessWidget {
  const ReIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final ReIconId icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: ReColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
          side: const BorderSide(color: ReColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: ReSpace.touch,
            child: Center(child: ReIcon(icon, size: 20)),
          ),
        ),
      ),
    );
  }
}
