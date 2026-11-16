import 'package:flutter/widgets.dart';

/// Box shadows drawn only outside the shape, like CSS `box-shadow`. Flutter's
/// own shadows also show through translucent fills, which CSS never does.
class OuterShadowPainter extends CustomPainter {
  const OuterShadowPainter({required this.radius, required this.shadows});

  final double radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect((Offset.zero & size).inflate(200)),
      Path()..addRRect(shape),
    );
    canvas
      ..save()
      ..clipPath(outside);
    // CSS paints the first shadow on top, so draw the list backwards.
    for (final shadow in shadows.reversed) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OuterShadowPainter old) =>
      old.radius != radius || old.shadows != shadows;
}
