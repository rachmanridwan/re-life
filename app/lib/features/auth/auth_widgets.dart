import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';

/// "Continue with …" button (outlined, 50 high, radius 14).
class SocialButton extends StatelessWidget {
  const SocialButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: ReColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ReRadius.tile),
          side: const BorderSide(color: ReColors.borderStrong),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.tile),
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            alignment: Alignment.center,
            child: Text(
              label,
              style: ReText.ui(
                15,
                weight: 600,
                color: onPressed == null ? ReColors.subtle : ReColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.label = 'or with email'});
  final String label;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: ReColors.border)),
    );
    return Row(
      children: [
        line,
        const SizedBox(width: 10),
        Text(label, style: ReText.caption),
        const SizedBox(width: 10),
        line,
      ],
    );
  }
}

class BackSquare extends StatelessWidget {
  const BackSquare({super.key});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: ReIconButton(
      icon: ReIconId.back,
      semanticLabel: 'Back',
      onPressed: () =>
          context.canPop() ? context.pop() : context.go('/welcome'),
    ),
  );
}

/// Password field with the eye toggle from the design.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.errorText,
    this.onSubmitted,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    return ReTextField(
      label: 'Password',
      hint: widget.hint,
      icon: ReIconId.lock,
      controller: widget.controller,
      obscureText: !_show,
      onChanged: widget.onChanged,
      errorText: widget.errorText,
      autofillHints: const [AutofillHints.password],
      suffix: Semantics(
        button: true,
        label: _show ? 'Hide password' : 'Show password',
        excludeSemantics: true,
        onTap: () => setState(() => _show = !_show),
        child: InkWell(
          borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
          onTap: () => setState(() => _show = !_show),
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: ReIcon(
                ReIconId.eye,
                size: 18,
                color: _show ? ReColors.accent : ReColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows an error or info line under a form.
class FormMessage extends StatelessWidget {
  const FormMessage(this.text, {super.key, this.isError = true});
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: ReText.ui(
        13,
        color: isError ? ReColors.warningText : ReColors.successText,
      ),
    ),
  );
}

bool looksLikeEmail(String v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
