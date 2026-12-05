import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/svg_path.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sparkle.dart';
import 'splash_timeline.dart';

/// The app-name wordmark: it pops in, then floats, with three sparkles on it.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: clock,
    builder: (context, t) {
      final scale = SplashTimeline.popScale(t);
      return Opacity(
        opacity: SplashTimeline.popOpacity(t).clamp(0, 1),
        child: Transform(
          alignment: Alignment.center,
          // CSS `scale() translateY()`: the lift is scaled too.
          transform: Matrix4.identity()
            ..scaleByDouble(scale, scale, 1, 1)
            ..translateByDouble(0, SplashTimeline.popDy(t), 0, 1),
          child: Transform.translate(
            offset: Offset(0, SplashTimeline.bobDy(t)),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const _Wordmark(),
                Positioned(left: 4, top: -6, child: _GoldSparkle(clock: clock)),
                const Positioned(
                  left: 48,
                  top: 14,
                  child: Sparkle(outer: 9, inner: 2, period: 2.6, delay: -1),
                ),
                const Positioned(
                  right: 2,
                  bottom: 22,
                  child: Sparkle(
                    outer: 11,
                    inner: 22 / 9,
                    period: 3,
                    delay: -.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// The lettering, drawn as stacked layers like the design: a soft shadow, a
/// hard shadow (both cast by the bare letters, as CSS text-shadow does), an
/// indigo outline, a gold rim and the gold-gradient face.
class _Wordmark extends StatelessWidget {
  const _Wordmark();

  static const _size = 132.0;
  static const _lineHeight = 1.15;
  static const _indent = EdgeInsets.symmetric(horizontal: 18);

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: Strings.appName,
    excludeSemantics: true,
    child: RepaintBoundary(
      child: Stack(
        children: [
          Transform.translate(
            offset: const Offset(0, 18),
            child: Opacity(
              opacity: .6,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: 15,
                  sigmaY: 15,
                  tileMode: TileMode.decal,
                ),
                child: const _Letters(color: Color(0xFF080420)),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, 8),
            child: const _Letters(color: Color(0xFF160D45)),
          ),
          const _Letters(color: AppColors.ink, outline: 18),
          const _Letters(color: AppColors.gold, outline: 6),
          Padding(
            padding: _indent,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFF4D2),
                  Color(0xFFFFC63D),
                ],
                stops: [0, .46, 1],
              ).createShader(bounds),
              child: Text(
                Strings.appName,
                softWrap: false,
                style: AppText.display(
                  size: _size,
                  color: const Color(0xFFFFFFFF),
                  height: _lineHeight,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The word filled in [color], and also outlined [outline] px wide in the same
/// color when that is above 0, so it reads as one fat silhouette.
class _Letters extends StatelessWidget {
  const _Letters({required this.color, this.outline = 0});

  final Color color;
  final double outline;

  Widget _text({Color? color, Paint? foreground}) => Text(
    Strings.appName,
    softWrap: false,
    style: AppText.display(
      size: _Wordmark._size,
      color: color,
      foreground: foreground,
      height: _Wordmark._lineHeight,
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: _Wordmark._indent,
    child: Stack(
      children: [
        _text(color: color),
        if (outline > 0)
          _text(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = outline
              ..color = color,
          ),
      ],
    ),
  );
}

/// The big gold four-point star: it swells and turns, with a warm glow.
class _GoldSparkle extends StatelessWidget {
  const _GoldSparkle({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: clock,
    builder: (context, t) {
      final scale = SplashTimeline.sparkScale(t);
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..scaleByDouble(scale, scale, 1, 1)
          ..rotateZ(SplashTimeline.sparkDegrees(t) * math.pi / 180),
        child: const CustomPaint(
          size: Size.square(40),
          painter: _GoldSparklePainter(),
        ),
      );
    },
  );
}

class _GoldSparklePainter extends CustomPainter {
  const _GoldSparklePainter();

  static const _shape = 'M0 -19L4 -4L19 0L4 4L0 19L-4 4L-19 0L-4 -4Z';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final path = parseSvgPath(_shape);
    final glow = Paint()
      ..color = const Color.fromRGBO(255, 220, 130, .9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas
      ..drawPath(path, glow)
      ..drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFBE6), Color(0xFFFFD873), Color(0xFFF2A11F)],
            stops: [0, .5, 1],
          ).createShader(path.getBounds()),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.goldDeep,
      );
  }

  @override
  bool shouldRepaint(_GoldSparklePainter old) => false;
}
