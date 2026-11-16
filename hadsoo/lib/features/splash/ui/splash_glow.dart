import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/widgets/sequence.dart';
import 'splash_timeline.dart';

/// The warm halo behind the wordmark. It breathes: brighter and a little
/// larger every 4 s.
class SplashHalo extends StatelessWidget {
  const SplashHalo({super.key, required this.clock});

  static const size = 380.0;

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: clock,
    builder: (context, t) => Opacity(
      opacity: SplashTimeline.haloOpacity(t),
      child: Transform.scale(
        scale: SplashTimeline.haloScale(t),
        child: const RepaintBoundary(
          child: CustomPaint(size: Size.square(size), painter: _HaloPainter()),
        ),
      ),
    ),
  );
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawCircle(
      rect.center,
      size.width / 2,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color.fromRGBO(255, 226, 176, .75),
            Color.fromRGBO(247, 168, 196, .28),
            Color.fromRGBO(247, 168, 196, 0),
          ],
          stops: [0, .45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => false;
}

/// Sixteen soft light rays that turn slowly around the wordmark.
class SplashRays extends StatelessWidget {
  const SplashRays({super.key, required this.clock});

  static const size = 460.0;

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: clock,
    builder: (context, t) => Transform.rotate(
      angle: SplashTimeline.raysDegrees(t) * math.pi / 180,
      child: const RepaintBoundary(
        child: CustomPaint(size: Size.square(size), painter: _RaysPainter()),
      ),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  static const _rays = 16;

  /// The design draws the rays in a 320 box; each is a thin wedge whose far
  /// edge is 169.2 from the center and 32.6 wide.
  static const _reach = 169.2;
  static const _halfWidth = 16.3;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / 320);
    // One path, so overlapping wedges are not painted twice.
    final path = Path();
    for (var i = 0; i < _rays; i++) {
      final a = i * 2 * math.pi / _rays;
      final cos = math.cos(a), sin = math.sin(a);
      path
        ..moveTo(0, 0)
        ..lineTo(
          _reach * cos + _halfWidth * sin,
          _reach * sin - _halfWidth * cos,
        )
        ..lineTo(
          _reach * cos - _halfWidth * sin,
          _reach * sin + _halfWidth * cos,
        )
        ..close();
    }
    // The wedges are .14 opaque inside a layer that is .9 opaque.
    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFFE7B8).withValues(alpha: .14 * .9),
    );
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}
