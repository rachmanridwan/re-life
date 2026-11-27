import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// The six-attribute radar from the Status screen (180 x 180 viewBox, shown at 170 px).
/// [values] are 0..99 in STR, AGI, VIT, INT, DEX, WIL order (clockwise from the top).
class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.values,
    this.size = 170,
    required this.semanticLabel,
  });

  final List<double> values;
  final double size;
  final String semanticLabel;

  static const labels = ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _RadarPainter(values),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.values);
  final List<double> values;

  static const _radius = 70.0;
  static const _center = Offset(90, 90);

  Offset _vertex(int i, double r) {
    final a = (-90 + 60 * i) * math.pi / 180;
    return _center + Offset(math.cos(a), math.sin(a)) * r;
  }

  Path _polygon(double Function(int) radius) {
    final p = Path();
    for (var i = 0; i < 6; i++) {
      final v = _vertex(i, radius(i));
      i == 0 ? p.moveTo(v.dx, v.dy) : p.lineTo(v.dx, v.dy);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 180);
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(_polygon((_) => _radius), grid..color = ReColors.border);
    canvas.drawPath(_polygon((_) => _radius / 2), grid..color = ReColors.track);

    final data = _polygon((i) => _radius * (values[i].clamp(0, 99)) / 99);
    canvas.drawPath(
      data,
      Paint()..color = ReColors.accent.withValues(alpha: 0.14),
    );
    canvas.drawPath(
      data,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = ReColors.accent,
    );

    for (var i = 0; i < 6; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: RadarChart.labels[i],
          style: ReText.ui(11, color: ReColors.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = _vertex(i, 84) + const Offset(0, 0);
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.values.toString() != values.toString();
}
