// The desert horizon: overlapping dunes with sharp crests, one face catching
// faint light from the left and the other in shadow.
import 'dart:math' as math;

import 'sky_noise.dart';

class _Dune {
  const _Dune(
    this.x,
    this.y,
    this.left,
    this.right,
    this.drop,
    this.lit,
    this.shade,
    this.ripple,
  );

  /// The summit, and how far each flank reaches before falling [drop].
  final double x, y, left, right, drop;
  final Rgb lit, shade;

  /// Strength of the wind ripples; far dunes show none.
  final double ripple;
}

/// Far to near.
const _dunes = [
  _Dune(70, 562, 150, 190, 34, (73, 55, 60), (45, 36, 49), 0),
  _Dune(318, 551, 215, 125, 44, (78, 58, 62), (42, 34, 47), 0),
  _Dune(196, 588, 270, 180, 68, (104, 73, 57), (35, 27, 34), .5),
  _Dune(-22, 606, 130, 300, 92, (96, 66, 52), (30, 23, 30), .7),
  _Dune(356, 622, 290, 95, 84, (108, 73, 52), (22, 17, 22), 1),
  _Dune(128, 668, 260, 340, 72, (76, 51, 39), (14, 11, 15), 1.2),
];

const _plain = (35.0, 28.0, 39.0);

/// The color at logical point ([x], [y]), drawing the sand over [behind].
Rgb paintDunes(Rgb behind, double x, double y, double scale) {
  double cover(double top) => ((y - top) * scale + .5).clamp(0.0, 1.0);

  final horizon = 574 + (fbm(x / 60, 31.5, 4) - .5) * 9;
  var color = lerpRgb(behind, _plain, cover(horizon));

  for (final d in _dunes) {
    final reach = x < d.x ? d.left : d.right;
    final top =
        d.y +
        d.drop * math.pow((x - d.x).abs() / reach, 1.28) +
        (fbm(x / 38, d.y, 3) - .5) * 3.5;
    final covered = cover(top);
    if (covered == 0) continue;

    final depth = math.max(0.0, y - d.y);
    // The crest line wanders down from the summit.
    final crest =
        d.x +
        depth * .95 +
        math.sin(depth / 16) * 9 * math.min(1.0, depth / 22) +
        (fbm(depth / 21, d.x, 3) - .5) * 14 * math.min(1.0, depth / 30);
    final shaded = ((x - crest) * scale / 2.4 + .5).clamp(0.0, 1.0);
    final fade = 1 - .42 * (depth / 120).clamp(0.0, 1.0);
    final lit = (d.lit.$1 * fade, d.lit.$2 * fade, d.lit.$3 * fade);
    var sand = lerpRgb(lit, d.shade, shaded);

    // The lit face glows toward its crest; sand is never one flat tone.
    final glow = gauss(crest - x, 34) * (1 - shaded) * 13 * d.ripple;
    final mottle = (fbm(x / 27 + d.x, y / 11, 4) - .5) * 11;
    // Haze settles in the hollows and softens one dune against the next.
    final hollow = smoothStep(26, 105, y - top) * .34;

    final wave = math.sin(y * 1.3 + x * .22 + fbm(x / 36, y / 19, 4) * 21);
    final ripple = wave * 5.2 * d.ripple * (1 - shaded * .72);
    // A thin catch of light along the windward edge.
    final rim = x < d.x && y - top < 1.3 ? 17.0 : 0.0;
    final grain = (hash((x * scale).round(), (y * scale).round()) - .5) * 4;
    sand = (
      sand.$1 + ripple + rim + grain + glow + mottle,
      sand.$2 + ripple * .75 + rim * .75 + grain + glow * .68 + mottle * .75,
      sand.$3 + ripple * .55 + rim * .6 + grain + glow * .42 + mottle * .6,
    );
    sand = lerpRgb(sand, _plain, hollow);
    color = lerpRgb(color, sand, covered);
  }
  return color;
}
