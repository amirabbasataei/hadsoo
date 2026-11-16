import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../utils/svg_path.dart';
import 'sky_shapes.dart';
import 'sparkle.dart';

/// The twilight sky behind every screen. Drawn for the design's 411x914 frame
/// and scaled to cover whatever size it is given.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key});

  static const _width = 411.0;
  static const _height = 914.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = math.max(
        constraints.maxWidth / _width,
        constraints.maxHeight / _height,
      );
      return ClipRect(
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: _width * scale,
          maxHeight: _height * scale,
          child: SizedBox(
            width: _width * scale,
            height: _height * scale,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: _width,
                height: _height,
                child: Stack(
                  children: [
                    const RepaintBoundary(
                      child: CustomPaint(
                        size: Size(_width, _height),
                        painter: _SkyPainter(),
                      ),
                    ),
                    for (final (x, y, outer, inner, period, delay)
                        in skySparkles)
                      Positioned(
                        left: x - outer,
                        top: y - outer,
                        child: Sparkle(
                          outer: outer,
                          inner: inner,
                          period: period,
                          delay: delay,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  static const _frame = Rect.fromLTWH(0, 0, 411, 914);

  Shader _vertical(Rect rect, List<Color> colors, [List<double>? stops]) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(rect);

  /// Radial gradient on an ellipse, like SVG objectBoundingBox gradients.
  void _glow(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Color color,
    double alpha, {
    double rotation = 0,
  }) {
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(rotation)
      ..scale(rx, ry);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(const Rect.fromLTWH(-1, -1, 2, 2)),
    );
    canvas.restore();
  }

  void _hills(
    Canvas canvas,
    String data,
    List<Color> colors,
    List<double>? stops, [
    double opacity = 1,
  ]) {
    final path = parseSvgPath(data);
    final paint = Paint()..shader = _vertical(path.getBounds(), colors, stops);
    if (opacity < 1) {
      canvas.saveLayer(
        path.getBounds(),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
      canvas.drawPath(path, paint);
      canvas.restore();
    } else {
      canvas.drawPath(path, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      _frame,
      Paint()
        ..shader = _vertical(
          _frame,
          const [
            Color(0xFF140E42),
            Color(0xFF2C2276),
            Color(0xFF5A3A9E),
            Color(0xFFB25DA6),
            Color(0xFFF49C8B),
          ],
          const [0, .32, .58, .8, 1],
        ),
    );
    _glow(
      canvas,
      const Offset(205.5, 914),
      .55 * 411,
      .55 * 914,
      const Color(0xFFFFD3A8),
      .75,
    );
    _glow(
      canvas,
      const Offset(230, 250),
      300,
      70,
      const Color(0xFFE9DDFF),
      .2,
      rotation: -28 * math.pi / 180,
    );

    for (final (x, y, r, o) in skyStars) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = Color.fromRGBO(255, 255, 255, o),
      );
    }

    // Shooting-star streak.
    canvas.drawPath(
      Path()
        ..moveTo(150, 250)
        ..lineTo(212, 226)
        ..lineTo(213, 229)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color.fromRGBO(255, 255, 255, 0),
            Color.fromRGBO(255, 255, 255, .72),
          ],
        ).createShader(const Rect.fromLTWH(150, 226, 63, 24)),
    );

    // Crescent moon.
    canvas.save();
    canvas.translate(42, 218);
    _glow(canvas, Offset.zero, 70, 70, const Color(0xFFFFF0C2), .55);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 26)),
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(10, -7), radius: 23)),
    );
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFFFF1C9));
    canvas.restore();

    // Ringed planet.
    canvas.save();
    canvas.translate(396, 310);
    canvas.drawCircle(
      Offset.zero,
      17,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFC68E), Color(0xFFD8577F)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 17)),
    );
    canvas.rotate(-18 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 60, height: 14),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color.fromRGBO(255, 217, 184, .75),
    );
    canvas.restore();

    for (final data in skySideCloudPaths) {
      _hills(
        canvas,
        data,
        const [Color(0xFF7B5BBE), Color(0xFF4E3592)],
        null,
        .85,
      );
    }
    _hills(
      canvas,
      skyFarHills,
      const [Color(0xFF8A64C4), Color(0xFF6B4AA8), Color(0xFF4A3288)],
      const [0, .35, 1],
      .9,
    );
    _hills(
      canvas,
      skyMidHills,
      const [Color(0xFFFFC9D6), Color(0xFFD88BBE), Color(0xFF8C5AAE)],
      const [0, .4, 1],
    );
    _hills(
      canvas,
      skyFrontHills,
      const [Color(0xFFFFE2D2), Color(0xFFF3A7B8), Color(0xFFA86AB4)],
      const [0, .4, 1],
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) => false;
}
