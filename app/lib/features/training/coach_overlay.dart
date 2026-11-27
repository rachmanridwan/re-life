import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';

/// Coach marks on the REAL screen: a dark scrim with a cut-out around the widget a step points at,
/// and a card that explains it. Targets are located through the keys of the live widgets, so what is
/// highlighted is exactly what the user will use afterwards.
class CoachOverlay extends StatefulWidget {
  const CoachOverlay({
    super.key,
    required this.steps,
    required this.targets,
    required this.onFinish,
    required this.onSkip,
  });

  final List<TourStep> steps;

  /// One key per step; the step points at the widget carrying it.
  final List<GlobalKey> targets;
  final VoidCallback onFinish;
  final VoidCallback onSkip;

  @override
  State<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<CoachOverlay> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  Future<void> _reveal() async {
    final ctx = widget.targets[_i].currentContext;
    if (ctx != null)
      await Scrollable.ensureVisible(
        ctx,
        alignment: 0.25,
        duration: const Duration(milliseconds: 250),
      );
    if (mounted) setState(() {});
  }

  Rect? _targetRect(BuildContext overlayContext) {
    final target = widget.targets[_i].currentContext?.findRenderObject();
    final me = overlayContext.findRenderObject();
    if (target is! RenderBox || me is! RenderBox || !target.attached)
      return null;
    return target.localToGlobal(Offset.zero, ancestor: me) & target.size;
  }

  void _next() {
    if (_i == widget.steps.length - 1) return widget.onFinish();
    setState(() => _i++);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_i];
    final last = _i == widget.steps.length - 1;
    return LayoutBuilder(
      builder: (context, box) {
        final rect = _targetRect(context)?.inflate(6);
        final below = rect == null || rect.center.dy < box.maxHeight / 2;
        return Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: CustomPaint(painter: _ScrimPainter(rect)),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: below
                  ? (rect == null
                        ? box.maxHeight * 0.35
                        : (rect.bottom + 12)
                              .clamp(0, box.maxHeight - 240)
                              .toDouble())
                  : null,
              bottom: below
                  ? null
                  : (box.maxHeight - (rect.top - 12))
                        .clamp(0, box.maxHeight - 120)
                        .toDouble(),
              child: Semantics(
                container: true,
                label:
                    'Tour step ${_i + 1} of ${widget.steps.length}: ${step.title}',
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ReColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E36),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '99',
                              style: ReText.mono(10, color: ReColors.darkIcon),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              TutorialStrings.futureYou,
                              style: ReText.ui(
                                12,
                                weight: 600,
                                color: ReColors.muted,
                              ),
                            ),
                          ),
                          Text(
                            '${_i + 1} / ${widget.steps.length}',
                            style: ReText.mono(
                              12,
                              weight: 500,
                              color: ReColors.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(step.title, style: ReText.heading(18)),
                      const SizedBox(height: 6),
                      Text(
                        step.body,
                        style: ReText.ui(
                          14,
                          color: const Color(0xFF3F3F46),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ReButton(
                              label: TutorialStrings.tourSkip,
                              variant: ReButtonVariant.secondary,
                              expand: true,
                              onPressed: widget.onSkip,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ReButton(
                              label: last
                                  ? TutorialStrings.tourDone
                                  : TutorialStrings.tourNext,
                              expand: true,
                              onPressed: _next,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter(this.hole);
  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (hole != null)
      path.addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(22)));
    canvas.drawPath(
      path..fillType = PathFillType.evenOdd,
      Paint()..color = const Color(0xB8111113),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.hole != hole;
}
