import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import 'icon_paths.dart';
import 'tokens.dart';

export 'icon_paths.dart' show ReIconId;

/// Stroke icon on a 24 grid. Stroke is 1.8, or 1.5 from 40 px up (as on the canvas).
class ReIcon extends StatelessWidget {
  const ReIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color = ReColors.ink,
    this.semanticLabel,
  });

  final ReIconId icon;
  final double size;
  final Color color;

  /// Icons are decorative by default (like `aria-hidden` on the canvas).
  final String? semanticLabel;

  static final Map<ReIconId, Path> _cache = {};

  static Path pathFor(ReIconId icon) =>
      _cache.putIfAbsent(icon, () => parseSvgPathData(icon.pathData));

  static double strokeFor(double size) => size >= 40 ? 1.5 : 1.8;

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(pathFor(icon), color, strokeFor(size)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painter);
    return Semantics(label: semanticLabel, image: true, child: painter);
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.path, this.color, this.strokeWidth);

  final Path path;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path || old.color != color || old.strokeWidth != strokeWidth;
}
