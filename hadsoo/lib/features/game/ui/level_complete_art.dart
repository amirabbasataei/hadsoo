import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/svg_path.dart';

class LevelRibbon extends StatelessWidget {
  const LevelRibbon({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const CustomPaint(size: Size(383, 56), painter: RibbonPainter()),
      Positioned(
        left: 30,
        top: 0,
        width: 323,
        height: 44,
        child: Center(
          child: Text(
            text,
            style: AppText.display(
              size: 23,
              color: const Color(0xFFFFFFFF),
              shadows: const [
                Shadow(color: AppColors.ribbonText, offset: Offset(0, 2)),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class RibbonPainter extends CustomPainter {
  const RibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color c) => Paint()..color = c;
    canvas.drawPath(
      parseSvgPath('M0 12H40V56H0L12 34Z'),
      fill(AppColors.ribbonFold),
    );
    canvas.drawPath(
      parseSvgPath('M383 12H343V56H383L371 34Z'),
      fill(AppColors.ribbonFold),
    );
    canvas.drawPath(
      parseSvgPath('M30 44L40 56V44Z'),
      fill(AppColors.ribbonShade),
    );
    canvas.drawPath(
      parseSvgPath('M353 44L343 56V44Z'),
      fill(AppColors.ribbonShade),
    );
    canvas.drawPath(
      parseSvgPath('M30 0H353V44H30Z'),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.coralTop, AppColors.coralBottom],
        ).createShader(const Rect.fromLTWH(30, 0, 323, 44)),
    );
    canvas.drawLine(
      const Offset(30, 6),
      const Offset(353, 6),
      Paint()
        ..color = const Color.fromRGBO(255, 255, 255, .35)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(RibbonPainter old) => false;
}

/// The two inner outlines of the panel frame.
class PanelRingsPainter extends CustomPainter {
  const PanelRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final padding = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(32),
    ).deflate(3);
    canvas.drawDRRect(
      padding.deflate(5),
      padding.deflate(6.5),
      Paint()..color = const Color.fromRGBO(255, 211, 107, .4),
    );
    canvas.drawDRRect(
      padding,
      padding.deflate(5),
      Paint()..color = const Color(0xFF2A1F70),
    );
  }

  @override
  bool shouldRepaint(PanelRingsPainter old) => false;
}

class RaysPainter extends CustomPainter {
  const RaysPainter();

  static const _rays =
      'M160 160L329.2 143.7L329.2 176.3ZM160 160L322.6 209.7L310.1 239.8ZM160 160L291.2 268.1L268.1 291.2ZM160 160L239.8 310.1L209.7 322.6ZM160 160L176.3 329.2L143.7 329.2ZM160 160L110.3 322.6L80.2 310.1ZM160 160L51.9 291.2L28.8 268.1ZM160 160L9.9 239.8L-2.6 209.7ZM160 160L-9.2 176.3L-9.2 143.7ZM160 160L-2.6 110.3L9.9 80.2ZM160 160L28.8 51.9L51.9 28.8ZM160 160L80.2 9.9L110.3 -2.6ZM160 160L143.7 -9.2L176.3 -9.2ZM160 160L209.7 -2.6L239.8 9.9ZM160 160L268.1 28.8L291.2 51.9ZM160 160L310.1 80.2L322.6 110.3Z';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320);
    canvas.drawCircle(
      const Offset(160, 160),
      110,
      Paint()
        ..shader =
            const RadialGradient(
              colors: [
                Color.fromRGBO(255, 231, 168, .6),
                Color.fromRGBO(255, 231, 168, 0),
              ],
            ).createShader(
              Rect.fromCircle(center: const Offset(160, 160), radius: 110),
            ),
    );
    canvas.drawPath(
      parseSvgPath(_rays),
      Paint()..color = const Color.fromRGBO(255, 231, 168, .22),
    );
  }

  @override
  bool shouldRepaint(RaysPainter old) => false;
}

/// Eight short strokes and a ring that flash around a star as it lands.
class StarBurstPainter extends CustomPainter {
  const StarBurstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 68);
    canvas.translate(34, 34);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.goldLight
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        Offset(20 * math.cos(a), 20 * math.sin(a)),
        Offset(34 * math.cos(a), 34 * math.sin(a)),
        stroke..strokeWidth = 3,
      );
    }
    canvas.drawCircle(
      Offset.zero,
      26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.goldLight.withValues(alpha: .7),
    );
  }

  @override
  bool shouldRepaint(StarBurstPainter old) => false;
}
