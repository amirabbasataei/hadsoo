import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/star_canvas.dart';
import '../data/constellations.dart';
import 'constellation_painter.dart';

/// A constellation the player has not reached yet: its stars as faint points
/// and a few faint links, with nothing to say which level is which.
class HiddenConstellationPainter extends CustomPainter {
  const HiddenConstellationPainter(this.constellation, {this.scale = 1});

  final Constellation constellation;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final stars = [
      for (var i = 0; i < constellation.stars.length; i++)
        ConstellationPainter.starAt(constellation, i, size),
    ];
    for (final (a, b) in constellation.links) {
      StarCanvas.link(
        canvas,
        stars[a],
        stars[b],
        StarCanvas.stroke(NightColors.starBlue.withValues(alpha: .3), .8),
        gap: 6 * scale,
      );
    }
    for (final star in stars) {
      StarCanvas.star(
        canvas,
        star,
        1.8 * scale,
        11 * scale,
        NightColors.starBlue,
      );
    }
  }

  @override
  bool shouldRepaint(HiddenConstellationPainter old) =>
      old.constellation != constellation || old.scale != scale;
}
