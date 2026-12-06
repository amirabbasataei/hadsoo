import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/star_canvas.dart';

/// Draws a revealed figure like a faint engraving: a haze, fine strokes and star
/// dust inside the outline, then the outline. [scale] is 1 at the size the
/// strokes were designed for.
void paintEngraving(Canvas canvas, Path outline, Color tone, double scale) {
  canvas.drawPath(
    outline,
    Paint()
      ..color = tone.withValues(alpha: .2)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * scale),
  );
  final bounds = outline.getBounds();
  final random = math.Random(3);
  final strokes = (bounds.width * bounds.height / scale / scale / 40).round();
  canvas
    ..save()
    ..clipPath(outline);
  for (var i = 0; i < strokes; i++) {
    final p = Offset(
      bounds.left + random.nextDouble() * bounds.width,
      bounds.top + random.nextDouble() * bounds.height,
    );
    if (!outline.contains(p)) continue;
    final lean =
        ((p.dx - bounds.center.dx) * .11 / scale +
            (random.nextDouble() - .5) * 5) *
        scale;
    final length = (7 + random.nextDouble() * 11) * scale;
    canvas.drawPath(
      Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(
          p.dx + lean,
          p.dy - length * .45,
          p.dx + lean * .55,
          p.dy - length,
        ),
      StarCanvas.stroke(
        tone.withValues(alpha: .16 + random.nextDouble() * .34),
        .8,
      ),
    );
    canvas.drawCircle(
      p,
      random.nextDouble() * .7,
      Paint()
        ..color = NightColors.starWhite.withValues(
          alpha: random.nextDouble() * .5,
        ),
    );
  }
  canvas.restore();
  canvas.drawPath(outline, StarCanvas.stroke(tone.withValues(alpha: .7), 1));
}
