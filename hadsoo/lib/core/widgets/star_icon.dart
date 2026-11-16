import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../utils/svg_path.dart';

enum StarStyle {
  /// Small gold star in the star meter.
  meterGold,

  /// Unreachable star in the star meter.
  meterEmpty,

  /// Dark slot for a star that was not earned.
  slotEmpty,

  /// Big earned star on the result panel, with a glow and a shine mark.
  panelGold,
}

const _starPath =
    'M24 4.5L29.5 17.9L44 19L32.9 28.4L36.3 42.5L24 34.9L11.7 42.5L15.1 28.4L4 19L18.5 17.9Z';

class StarIcon extends StatelessWidget {
  const StarIcon({super.key, required this.size, required this.style});

  final double size;
  final StarStyle style;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _StarPainter(style));
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.style);

  final StarStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final path = parseSvgPath(_starPath);
    Paint stroke(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = c;
    final gold = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.starTop, AppColors.starMid, AppColors.starBottom],
        stops: [0, .5, 1],
      ).createShader(path.getBounds());

    switch (style) {
      case StarStyle.meterGold:
        canvas.drawPath(path, gold);
        canvas.drawPath(path, stroke(AppColors.goldDeep, 3));
      case StarStyle.meterEmpty:
        canvas.drawPath(path, Paint()..color = const Color(0xFF241A5E));
        canvas.drawPath(
          path,
          stroke(const Color.fromRGBO(255, 255, 255, .4), 3),
        );
      case StarStyle.slotEmpty:
        canvas.drawPath(path, Paint()..color = const Color(0xFF140C44));
        canvas.drawPath(path, stroke(const Color(0xFF4B3C9A), 2.5));
      case StarStyle.panelGold:
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color.fromRGBO(255, 200, 80, .6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawPath(path, gold);
        canvas.drawPath(path, stroke(AppColors.goldDeep, 2.4));
        canvas.drawPath(
          parseSvgPath('M24 11L27.6 19.8L37 20.6'),
          stroke(const Color.fromRGBO(255, 251, 224, .7), 2)
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.style != style;
}
