import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../utils/svg_path.dart';

/// The gold coin. [glow] adds the soft halo used while a coin is flying.
class CoinIcon extends StatelessWidget {
  const CoinIcon({
    super.key,
    required this.size,
    this.highlight = true,
    this.glow = false,
  });

  final double size;
  final bool highlight;
  final bool glow;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _CoinPainter(highlight: highlight, glow: glow),
  );
}

class _CoinPainter extends CustomPainter {
  const _CoinPainter({required this.highlight, required this.glow});

  final bool highlight;
  final bool glow;

  static const _center = Offset(13, 13);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 26);
    if (glow) {
      canvas.drawCircle(
        _center,
        12.3,
        Paint()
          ..color = const Color.fromRGBO(255, 210, 90, .75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    final bounds = Rect.fromCircle(center: _center, radius: 11.5);
    canvas.drawCircle(
      _center,
      11.5,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.goldLight, AppColors.coinBottom],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      _center,
      11.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.goldDeep,
    );
    canvas.drawCircle(
      _center,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.coinRing.withValues(alpha: .8),
    );
    canvas.drawPath(
      parseSvgPath(
        'M13 7.5L14.6 11.4L18.5 13L14.6 14.6L13 18.5L11.4 14.6L7.5 13L11.4 11.4Z',
      ),
      Paint()..color = AppColors.coinStar,
    );
    if (highlight) {
      canvas.save();
      canvas.translate(9.5, 8.5);
      canvas.rotate(-35 * 3.1415926535 / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 6, height: 3.2),
        Paint()..color = const Color.fromRGBO(255, 255, 255, .55),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CoinPainter old) =>
      old.highlight != highlight || old.glow != glow;
}
