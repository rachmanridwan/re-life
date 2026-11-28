import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';

/// Back to wherever the Trial or session was opened from (the hub, or a Training checklist).
void leave(BuildContext context, {String fallback = '/trials'}) =>
    context.canPop() ? context.pop() : context.go(fallback);

/// Dark frame used by the measurement screens: a back button, a title and the content.
class MeasureFrame extends StatelessWidget {
  const MeasureFrame({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.footer,
  });
  final String title;
  final List<Widget> children;
  final VoidCallback? onBack;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ReColors.darkBase,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Back',
                  excludeSemantics: true,
                  onTap: onBack ?? () => leave(context),
                  child: InkWell(
                    onTap: onBack ?? () => leave(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ReColors.darkRaised,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: ReIcon(
                          ReIconId.back,
                          size: 20,
                          color: ReColors.darkText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: ReText.heading(22, color: ReColors.darkText),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: children,
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: footer,
            ),
        ],
      ),
    ),
  );
}

/// A big monospace number with a caption (reps, seconds, metres, minutes).
class BigNumber extends StatelessWidget {
  const BigNumber(this.value, this.caption, {super.key});
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$caption: $value',
    excludeSemantics: true,
    child: Column(
      children: [
        Text(
          value,
          style: ReText.mono(72, weight: 500, color: ReColors.darkText),
        ),
        Text(caption, style: ReText.ui(14, color: ReColors.darkMuted)),
      ],
    ),
  );
}

/// A rounded dark panel with body text.
class InfoPanel extends StatelessWidget {
  const InfoPanel(this.text, {super.key, this.tone});
  final String text;
  final Color? tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ReColors.darkInfo,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: tone ?? ReColors.darkBorderSoft),
    ),
    child: Text(
      text,
      style: ReText.ui(14, color: ReColors.darkBody, height: 1.5),
    ),
  );
}

/// mm:ss
String clock(Duration d) {
  final s = d.inSeconds.clamp(0, 359999);
  return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
}
