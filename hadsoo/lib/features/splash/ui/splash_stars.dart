import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../../../core/widgets/outer_shadow.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sparkle.dart';
import 'splash_timeline.dart';

const _starlight = Color(0xFFFFF3C4);

/// Two dotted constellations high in the sky, each star twinkling on its own.
class SplashConstellations extends StatelessWidget {
  const SplashConstellations({super.key});

  /// Star x, y, radius, twinkle period (s) and delay (s), in the 411x914 frame.
  static const _stars = <(double, double, double, double, double)>[
    (58, 176, 2.4, 2.8, 0),
    (102, 142, 2, 3.4, -1),
    (150, 152, 2.8, 3, -2),
    (170, 120, 1.8, 3.6, -.5),
    (244, 118, 1.8, 3.2, -1.6),
    (262, 148, 2.8, 2.9, -.3),
    (310, 132, 2, 3.5, -2.4),
    (354, 168, 2.4, 3.1, -1.2),
  ];

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(
        child: CustomPaint(painter: _ConstellationLinesPainter()),
      ),
      for (final (x, y, r, period, delay) in _stars)
        Positioned(
          left: x - r,
          top: y - r,
          child: Twinkle(
            period: period,
            delay: delay,
            child: CustomPaint(
              size: Size.square(r * 2),
              painter: _StarDotPainter(r),
            ),
          ),
        ),
    ],
  );
}

class _ConstellationLinesPainter extends CustomPainter {
  const _ConstellationLinesPainter();

  static const _dash = 3.0;
  static const _gap = 5.0;
  static const _lines = [
    [Offset(58, 176), Offset(102, 142), Offset(150, 152), Offset(170, 120)],
    [Offset(244, 118), Offset(262, 148), Offset(310, 132), Offset(354, 168)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _starlight.withValues(alpha: .4);
    for (final points in _lines) {
      final path = Path()..addPolygon(points, false);
      for (final PathMetric metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += _dash + _gap) {
          canvas.drawPath(metric.extractPath(d, d + _dash), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ConstellationLinesPainter old) => false;
}

class _StarDotPainter extends CustomPainter {
  const _StarDotPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      radius,
      Paint()..color = _starlight,
    );
  }

  @override
  bool shouldRepaint(_StarDotPainter old) => old.radius != radius;
}

/// A streak of light that crosses the sky every [period] seconds, starting
/// after [delay]. It starts at [origin] and flies along [degrees].
class ShootingStar extends StatelessWidget {
  const ShootingStar({
    super.key,
    required this.clock,
    required this.origin,
    required this.degrees,
    required this.length,
    required this.period,
    required this.delay,
  });

  final Animation<double> clock;
  final Offset origin;
  final double degrees;
  final double length;
  final double period;
  final double delay;

  @override
  Widget build(BuildContext context) => Positioned(
    left: origin.dx,
    top: origin.dy,
    child: SequenceBuilder(
      sequence: clock,
      builder: (context, t) => Opacity(
        opacity: SplashTimeline.shootOpacity(t, period, delay),
        child: Transform(
          alignment: Alignment.topLeft,
          transform: Matrix4.identity()
            ..rotateZ(degrees * math.pi / 180)
            ..translateByDouble(
              SplashTimeline.shootX(t, period, delay),
              0,
              0,
              1,
            ),
          child: CustomPaint(
            painter: const OuterShadowPainter(
              radius: 1,
              shadows: [
                BoxShadow(
                  color: Color.fromRGBO(255, 255, 255, .7),
                  blurRadius: 6,
                ),
              ],
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                gradient: const LinearGradient(
                  colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                ),
              ),
              child: SizedBox(width: length, height: 2),
            ),
          ),
        ),
      ),
    ),
  );
}
