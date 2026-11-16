import 'package:flutter/widgets.dart';

/// A chunky keycap: flat face with a hard bottom edge and a soft drop shadow.
/// Used for letter tiles, keyboard keys and buttons.
class Keycap extends StatelessWidget {
  const Keycap({
    super.key,
    required this.color,
    required this.edge,
    required this.radius,
    this.depth = 4,
    this.soft,
    this.highlight,
    this.width,
    this.height,
    this.child,
  });

  final Color color;
  final Color edge;
  final double radius;

  /// Height of the hard edge below the face.
  final double depth;
  final BoxShadow? soft;

  /// Inner top light line (`inset 0 2px 0`).
  final Color? highlight;
  final double? width;
  final double? height;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: CustomPaint(
      foregroundPainter: highlight == null
          ? null
          : InsetShadowPainter(
              radius: radius,
              offsetY: 2,
              blur: 0,
              color: highlight!,
            ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          // CSS paints the first shadow on top; Flutter paints it first.
          boxShadow: [
            ?soft,
            BoxShadow(color: edge, offset: Offset(0, depth)),
          ],
        ),
        child: Center(child: child),
      ),
    ),
  );
}

/// CSS `inset 0 Ypx Bpx color` for a rounded box, drawn inside [inset].
class InsetShadowPainter extends CustomPainter {
  const InsetShadowPainter({
    required this.radius,
    required this.offsetY,
    required this.blur,
    required this.color,
    this.inset = 0,
  });

  final double radius;
  final double offsetY;
  final double blur;
  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(inset);
    final outer = Path()
      ..addRect(box.outerRect.inflate(blur * 3 + offsetY.abs() + 2));
    final hole = Path()..addRRect(box.shift(Offset(0, offsetY)));
    final paint = Paint()..color = color;
    if (blur > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2);
    }
    canvas
      ..save()
      ..clipRRect(box)
      ..drawPath(Path.combine(PathOperation.difference, outer, hole), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(InsetShadowPainter old) =>
      old.radius != radius ||
      old.offsetY != offsetY ||
      old.blur != blur ||
      old.color != color ||
      old.inset != inset;
}
