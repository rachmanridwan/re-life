import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../re_icon.dart';
import '../tokens.dart';

/// Labelled text field with an optional leading icon.
class ReTextField extends StatelessWidget {
  const ReTextField({
    super.key,
    required this.label,
    this.hint,
    this.icon,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.inputFormatters,
    this.suffix,
    this.textInputAction,
    this.autofillHints,
    this.errorText,
  });

  final String label;
  final String? hint;
  final ReIconId? icon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  /// Trailing widget, e.g. a 40 px show/hide-password button.
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The label is spoken as the field's own label (below), not as a separate line before it.
        ExcludeSemantics(child: Text(label, style: ReText.ui(13, weight: 600))),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: EdgeInsets.only(left: 14, right: suffix == null ? 14 : 6),
          decoration: BoxDecoration(
            color: ReColors.surface,
            borderRadius: BorderRadius.circular(ReRadius.tile),
            border: Border.all(color: ReColors.borderStrong),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                ReIcon(icon!, size: 18, color: ReColors.muted),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Semantics(
                  label: label,
                  hint: hint,
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    obscureText: obscureText,
                    onChanged: onChanged,
                    inputFormatters: inputFormatters,
                    textInputAction: textInputAction,
                    autofillHints: autofillHints,
                    cursorColor: ReColors.ink,
                    style: ReText.ui(15),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: ReText.ui(15, color: ReColors.subtle),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: ReText.ui(12, color: ReColors.warningText)),
        ],
      ],
    );
  }
}

/// 20 px ink checkbox with a 44 pt touch row.
class ReCheckbox extends StatelessWidget {
  const ReCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: label,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ReSpace.touch),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: value ? ReColors.ink : ReColors.surface,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: value ? ReColors.ink : ReColors.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: value
                    ? const Center(
                        child: ReIcon(
                          ReIconId.check,
                          size: 14,
                          color: ReColors.surface,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Flexible(child: Text(label, style: ReText.ui(14))),
            ],
          ),
        ),
      ),
    );
  }
}
