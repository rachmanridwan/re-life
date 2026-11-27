import 'package:flutter/material.dart';

import '../re_icon.dart';
import '../tokens.dart';

/// Tone of a [ReBadge]. Tier badges follow GAME_DESIGN §3.
enum ReBadgeTone {
  sensor(ReColors.accentTint, ReColors.accentText), // tier S
  platform(ReColors.accentTint, ReColors.accentText), // tier A
  proofInReview(ReColors.proofTint, ReColors.proofText), // tier B, unreviewed
  self(ReColors.paper, ReColors.muted), // tier C
  done(ReColors.successTint, ReColors.successText);

  const ReBadgeTone(this.bg, this.fg);
  final Color bg;
  final Color fg;
}

class ReBadge extends StatelessWidget {
  const ReBadge(this.label, {super.key, this.tone = ReBadgeTone.sensor});

  final String label;
  final ReBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(ReRadius.pill),
      ),
      child: Text(label, style: ReText.ui(11, weight: 600, color: tone.fg)),
    );
  }
}

enum ReChipStyle { filled, outlined, dashed }

/// Class / target chip.
class ReChip extends StatelessWidget {
  const ReChip(
    this.label, {
    super.key,
    this.icon,
    this.style = ReChipStyle.filled,
  });

  final String label;
  final ReIconId? icon;
  final ReChipStyle style;

  @override
  Widget build(BuildContext context) {
    final fg = switch (style) {
      ReChipStyle.filled => ReColors.surface,
      ReChipStyle.outlined => ReColors.ink,
      ReChipStyle.dashed => ReColors.muted,
    };
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            ReIcon(icon!, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Text(label, style: ReText.ui(12, weight: 600, color: fg)),
        ],
      ),
    );
    return switch (style) {
      ReChipStyle.filled => DecoratedBox(
        decoration: BoxDecoration(
          color: ReColors.ink,
          borderRadius: BorderRadius.circular(ReRadius.pill),
        ),
        child: content,
      ),
      ReChipStyle.outlined => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ReRadius.pill),
          border: Border.all(color: ReColors.borderStrong),
        ),
        child: content,
      ),
      ReChipStyle.dashed => CustomPaint(
        painter: _DashedPillPainter(ReColors.borderDashed),
        child: content,
      ),
    };
  }
}

class _DashedPillPainter extends CustomPainter {
  _DashedPillPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    ).deflate(0.5);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 3), paint);
        d += 6;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}
