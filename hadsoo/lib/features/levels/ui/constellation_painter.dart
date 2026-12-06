import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/utils/svg_path.dart';
import '../../../core/widgets/star_canvas.dart';
import '../data/constellations.dart';
import 'figure_engraving.dart';

/// A constellation as a star atlas shows it. Solved stars are sized by the
/// stars earned, with one dot each; the next star has a reticle; the rest are
/// rings joined by dotted lines. Once every star is solved the figure appears.
class ConstellationPainter extends CustomPainter {
  const ConstellationPainter({
    required this.constellation,
    required this.earned,
    this.golden = false,
  });

  /// The side of the square the sizes below were designed for.
  static const _designSide = 380.0;

  final Constellation constellation;

  /// Stars earned on each solved level, in the order they were played.
  final List<int> earned;
  final bool golden;

  /// The square the constellation is laid out in: the largest one that fits.
  static Rect boxIn(Size size) {
    final side = math.min(size.width, size.height);
    return Rect.fromLTWH(
      (size.width - side) / 2,
      (size.height - side) / 2,
      side,
      side,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = boxIn(size);
    final scale = box.width / _designSide;
    final tone = golden ? NightColors.brass : NightColors.starBlue;
    final stars = [
      for (final s in constellation.stars)
        box.topLeft + Offset(s.dx * box.width, s.dy * box.height),
    ];
    final figure = constellation.figure;
    if (figure != null && earned.length >= stars.length) {
      final w = box.width;
      final matrix = Matrix4(
        w,
        0,
        0,
        0,
        0,
        w,
        0,
        0,
        0,
        0,
        1,
        0,
        box.left,
        box.top,
        0,
        1,
      );
      paintEngraving(
        canvas,
        parseSvgPath(figure).transform(matrix.storage),
        tone,
        scale,
      );
    }

    for (final (a, b) in constellation.links) {
      if (math.max(a, b) < earned.length) {
        StarCanvas.link(
          canvas,
          stars[a],
          stars[b],
          StarCanvas.stroke(tone.withValues(alpha: .7), .9),
          gap: 10 * scale,
        );
      } else {
        StarCanvas.dotted(canvas, stars[a], stars[b], .55, scale: scale);
      }
    }
    for (var i = 0; i < stars.length; i++) {
      if (i < earned.length) {
        _solved(canvas, stars[i], earned[i], tone, scale);
      } else if (i == earned.length) {
        _next(canvas, stars[i], scale);
      } else {
        _locked(canvas, stars[i], scale);
      }
    }
  }

  void _solved(Canvas canvas, Offset at, int n, Color tone, double scale) {
    StarCanvas.star(
      canvas,
      at,
      (1.1 + n * .75) * scale,
      (5.0 + n * 6) * scale,
      tone,
      spikes: n == 3,
    );
    // One dot per star earned, so brightness is not the only cue.
    for (var s = 0; s < n; s++) {
      canvas.drawCircle(
        at + Offset((s - (n - 1) / 2) * 6, 14) * scale,
        1.4 * scale,
        Paint()..color = NightColors.brass,
      );
    }
  }

  void _next(Canvas canvas, Offset at, double scale) {
    StarCanvas.star(canvas, at, 2.6 * scale, 22 * scale, NightColors.brass);
    final reticle = StarCanvas.stroke(
      NightColors.brass.withValues(alpha: .9),
      1,
    );
    canvas.drawCircle(at, 13 * scale, reticle);
    for (var k = 0; k < 4; k++) {
      final d = Offset(math.cos(k * math.pi / 2), math.sin(k * math.pi / 2));
      canvas.drawLine(at + d * 17 * scale, at + d * 22 * scale, reticle);
    }
  }

  void _locked(Canvas canvas, Offset at, double scale) {
    canvas.drawCircle(
      at,
      5 * scale,
      StarCanvas.stroke(NightColors.starWhite.withValues(alpha: .75), 1),
    );
    canvas.drawCircle(
      at,
      1.1 * scale,
      Paint()..color = NightColors.starWhite.withValues(alpha: .7),
    );
  }

  @override
  bool shouldRepaint(ConstellationPainter old) =>
      old.constellation != constellation ||
      old.golden != golden ||
      !listEquals(old.earned, earned);
}
