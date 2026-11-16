import 'package:flutter/widgets.dart';

import '../utils/svg_path.dart';

/// Icon drawn from SVG path data in a square [viewBox].
class SvgIconData {
  const SvgIconData(this.paths, {this.viewBox = 24});

  final List<String> paths;
  final double viewBox;
}

/// Stroked icon, like `stroke="currentColor"` in the design's SVG.
class SvgIcon extends StatelessWidget {
  const SvgIcon(
    this.data, {
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 2,
    this.roundCaps = true,
    this.filled = false,
  });

  final SvgIconData data;
  final double size;
  final Color color;
  final double strokeWidth;
  final bool roundCaps;

  /// Fill the shapes instead of stroking them.
  final bool filled;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _SvgIconPainter(data, color, strokeWidth, roundCaps, filled),
  );
}

class _SvgIconPainter extends CustomPainter {
  _SvgIconPainter(
    this.data,
    this.color,
    this.strokeWidth,
    this.roundCaps,
    this.filled,
  );

  final SvgIconData data;
  final Color color;
  final double strokeWidth;
  final bool roundCaps;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / data.viewBox);
    final paint = Paint()
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = roundCaps ? StrokeCap.round : StrokeCap.butt;
    for (final d in data.paths) {
      canvas.drawPath(parseSvgPath(d), paint);
    }
  }

  @override
  bool shouldRepaint(_SvgIconPainter old) =>
      old.data != data ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.roundCaps != roundCaps ||
      old.filled != filled;
}
