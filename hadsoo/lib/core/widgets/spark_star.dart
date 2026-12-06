import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// A four-pointed star: glowing when [lit], an outline otherwise.
class SparkStar extends StatelessWidget {
  const SparkStar({super.key, required this.lit, this.size = 14});

  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SparkPainter(lit));
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.lit);

  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 14);
    final path = Path()
      ..moveTo(7, 0)
      ..quadraticBezierTo(8, 6, 14, 7)
      ..quadraticBezierTo(8, 8, 7, 14)
      ..quadraticBezierTo(6, 8, 0, 7)
      ..quadraticBezierTo(6, 6, 7, 0);
    if (lit) {
      canvas.drawPath(
        path,
        Paint()
          ..color = NightColors.starGlow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(path, Paint()..color = NightColors.starLight);
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = NightColors.muted,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.lit != lit;
}
