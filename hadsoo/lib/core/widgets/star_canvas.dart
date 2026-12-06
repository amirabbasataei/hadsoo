import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// The marks of a star atlas, drawn on a canvas: points of light, the lines
/// between them and the dotted lines of the part still to be discovered.
abstract final class StarCanvas {
  static Paint stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width
    ..color = color;

  /// A line between two stars that stops [gap] short of both. [grown] draws
  /// only that share of it, starting from [a].
  static void link(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint, {
    double gap = 10,
    double grown = 1,
  }) {
    final length = (b - a).distance;
    if (length <= gap * 2) return;
    final step = (b - a) / length;
    final from = a + step * gap;
    canvas.drawLine(from, Offset.lerp(from, b - step * gap, grown)!, paint);
  }

  /// A dotted line between two stars; [scale] shrinks the gaps and the pitch.
  static void dotted(
    Canvas canvas,
    Offset a,
    Offset b,
    double alpha, {
    double scale = 1,
  }) {
    final length = (b - a).distance;
    final step = (b - a) / length;
    final paint = Paint()
      ..color = NightColors.starBlue.withValues(alpha: alpha);
    for (var d = 10.0 * scale; d < length - 8 * scale; d += 6 * scale) {
      canvas.drawCircle(a + step * d, .85, paint);
    }
  }

  /// A point of light: halo, core and, for the brightest, diffraction spikes.
  static void star(
    Canvas canvas,
    Offset at,
    double core,
    double halo,
    Color tint, {
    bool spikes = false,
  }) {
    canvas.drawCircle(
      at,
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tint.withValues(alpha: .55),
            tint.withValues(alpha: .13),
            tint.withValues(alpha: 0),
          ],
          stops: const [0, .35, 1],
        ).createShader(Rect.fromCircle(center: at, radius: halo)),
    );
    if (spikes) {
      for (final d in const [Offset(1, 0), Offset(0, 1)]) {
        final from = at - d * halo * 1.15, to = at + d * halo * 1.15;
        canvas.drawLine(
          from,
          to,
          stroke(NightColors.starWhite, .7)
            ..shader = LinearGradient(
              begin: d.dx == 1 ? Alignment.centerLeft : Alignment.topCenter,
              end: d.dx == 1 ? Alignment.centerRight : Alignment.bottomCenter,
              colors: [
                tint.withValues(alpha: 0),
                tint.withValues(alpha: .85),
                tint.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromPoints(from, to).inflate(.5)),
        );
      }
    }
    canvas.drawCircle(
      at,
      core,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .5),
    );
  }
}
