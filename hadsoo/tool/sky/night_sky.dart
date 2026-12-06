// Natural night skies, computed pixel by pixel: the Milky Way
// with its dust lanes, a star field and a mountain or desert horizon.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'desert_dunes.dart';
import 'sky_noise.dart';

// The band runs from the upper right to the lower left of the frame.
const _bandX = 345.0, _bandY = 70.0;
final _bandAngle = math.atan2(590, -285);
final _dirX = math.cos(_bandAngle), _dirY = math.sin(_bandAngle);

/// Position along the band and signed distance from its middle line.
(double, double) _band(double x, double y) {
  final dx = x - _bandX, dy = y - _bandY;
  return (dx * _dirX + dy * _dirY, dx * -_dirY + dy * _dirX);
}

/// Brightness of the Milky Way and how much of it dust hides, both 0..1.
(double, double) _milkyWay(double x, double y) {
  final (along, across) = _band(x, y);
  if (across.abs() > 480) return (0, 0);
  final warp = (fbm(x / 95, y / 95, 4) - .5) * 70;
  final d = across + warp;
  final core = gauss(along - 430, 230);
  final width = 52 + core * 34;
  final clumps = fbm(along / 46 + 3, d / 34, 6);
  final glow =
      gauss(d, width) * (.18 + 1.5 * clumps * clumps) * (.55 + .65 * core) +
      gauss(d, width * 2.4) * .12;
  final rift = smoothStep(.47, .72, fbm(along / 70 + 11, d / 19 + 5, 6));
  final dust = rift * gauss(d - 6, width * .55);
  return (glow.clamp(0, 1), dust.clamp(0, 1));
}

double _farRidge(double x) {
  // A single snow-capped volcano stands over the range, toward the right.
  final peak = math.pow(math.max(0.0, 1 - (x - 322).abs() / 165), 1.55) * 78;
  return 694 -
      peak -
      (fbm(x / 75, 3.7) - .5) * 46 -
      (fbm(x / 13, 8.2, 4) - .5) * 9;
}

double _nearRidge(double x) =>
    726 - (fbm(x / 105, 21.4) - .5) * 70 - (fbm(x / 9, 4.4, 4) - .5) * 7;

enum Landscape { mountains, desert }

/// Renders the sky for a [width] x [height] logical frame at [scale] pixels per
/// logical pixel.
Future<ui.Image> renderNightSky({
  Landscape landscape = Landscape.mountains,
  int width = 411,
  int height = 914,
  double scale = 2,
}) {
  final w = (width * scale).round(), h = (height * scale).round();
  final desert = landscape == Landscape.desert;
  final light = Float32List(w * h * 3);

  for (var py = 0; py < h; py++) {
    final y = py / scale;
    final down = (y / 720).clamp(0.0, 1.0);
    for (var px = 0; px < w; px++) {
      final x = px / scale;
      var c = down < .6
          ? lerpRgb((4, 6, 13), (9, 15, 30), down / .6)
          : lerpRgb((9, 15, 30), (27, 39, 56), (down - .6) / .4);
      if (desert) {
        // Dust over the sand keeps the horizon warm.
        final haze = gauss(y - 560, 80);
        final warm = gauss(x - 120, 230) * gauss(y - 578, 55);
        c = (
          c.$1 + haze * 19 + warm * 48,
          c.$2 + haze * 13 + warm * 27,
          c.$3 + haze * 17 + warm * 14,
        );
      } else {
        // Faint airglow, and the warm light of a far town behind the range.
        final haze = gauss(y - 668, 62);
        final town = gauss(x - 55, 150) * gauss(y - 690, 58);
        c = (
          c.$1 + haze * 7 + town * 46,
          c.$2 + haze * 14 + town * 27,
          c.$3 + haze * 12 + town * 12,
        );
      }
      final (glow, dust) = _milkyWay(x, y);
      if (glow > 0) {
        final (along, _) = _band(x, y);
        final tint = lerpRgb(
          (92, 108, 142),
          (170, 146, 124),
          gauss(along - 430, 210),
        );
        final amount =
            glow *
            (1 - .82 * dust) *
            (1 - smoothStep(desert ? 450 : 560, desert ? 580 : 690, y) * .7);
        c = (
          c.$1 + tint.$1 * amount * .62,
          c.$2 + tint.$2 * amount * .62,
          c.$3 + tint.$3 * amount * .62,
        );
      }
      final grain = (hash(px, py) - .5) * 3.2;
      final i = (py * w + px) * 3;
      light[i] = c.$1 + grain;
      light[i + 1] = c.$2 + grain;
      light[i + 2] = c.$3 + grain;
    }
  }

  _scatterStars(light, w, h, scale);

  final bytes = Uint8List(w * h * 4);
  final far = [for (var px = 0; px < w; px++) _farRidge(px / scale)];
  final near = [for (var px = 0; px < w; px++) _nearRidge(px / scale)];
  for (var py = 0; py < h; py++) {
    final y = py / scale;
    for (var px = 0; px < w; px++) {
      final i = (py * w + px) * 3;
      var c = (light[i] + 0.0, light[i + 1] + 0.0, light[i + 2] + 0.0);
      if (desert) c = paintDunes(c, px / scale, y, scale);
      final farCover = desert
          ? 0.0
          : ((y - far[px]) * scale + .5).clamp(0.0, 1.0);
      if (farCover > 0) {
        final x = px / scale;
        final depth = y - far[px];
        var rock = lerpRgb(
          (19, 27, 42),
          (13, 19, 29),
          (depth / 50).clamp(0, 1),
        );
        // Snow in streaks below the summit.
        final streak = fbm(x / 5 + depth / 9, depth / 22, 4);
        final snow =
            gauss(x - 322, 40) *
            (1 - smoothStep(4, 34, depth + (streak - .5) * 40)) *
            smoothStep(.38, .62, streak);
        rock = lerpRgb(rock, (92, 108, 134), snow);
        c = lerpRgb(c, rock, farCover);
      }
      final nearCover = desert
          ? 0.0
          : ((y - near[px]) * scale + .5).clamp(0.0, 1.0);
      if (nearCover > 0) {
        final soil = fbm(px / scale / 14, y / 9, 4) * 5;
        c = lerpRgb(c, (3 + soil, 5 + soil, 9 + soil), nearCover);
      }
      final o = (py * w + px) * 4;
      bytes[o] = c.$1.round().clamp(0, 255);
      bytes[o + 1] = c.$2.round().clamp(0, 255);
      bytes[o + 2] = c.$3.round().clamp(0, 255);
      bytes[o + 3] = 255;
    }
  }

  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(bytes, w, h, ui.PixelFormat.rgba8888, done.complete);
  return done.future;
}

/// Many faint stars and few bright ones, in the colors of real star classes,
/// crowded along the Milky Way and thinned by its dust and by the horizon.
void _scatterStars(Float32List light, int w, int h, double scale) {
  const colors = <Rgb>[
    (170, 196, 255),
    (214, 226, 255),
    (255, 255, 255),
    (255, 255, 255),
    (255, 242, 214),
    (255, 214, 168),
    (255, 188, 150),
  ];
  final random = math.Random(7);
  final width = w / scale;

  void splat(double x, double y, double power, double sigma, Rgb color) {
    final cx = x * scale, cy = y * scale, s = sigma * scale;
    final reach = (s * 2.6).ceil();
    for (var py = cy.floor() - reach; py <= cy.floor() + reach; py++) {
      if (py < 0 || py >= h) continue;
      for (var px = cx.floor() - reach; px <= cx.floor() + reach; px++) {
        if (px < 0 || px >= w) continue;
        final dx = px - cx, dy = py - cy;
        final a = power * math.exp(-(dx * dx + dy * dy) / (s * s));
        final i = (py * w + px) * 3;
        light[i] += color.$1 * a;
        light[i + 1] += color.$2 * a;
        light[i + 2] += color.$3 * a;
      }
    }
  }

  void star(double x, double y) {
    if (x < 0 || x >= width || y < 0 || y > 700) return;
    final (_, dust) = _milkyWay(x, y);
    final magnitude = math.pow(random.nextDouble(), 7).toDouble();
    final dim = (1 - dust * .8) * (1 - smoothStep(540, 700, y) * .75);
    final color = colors[random.nextInt(colors.length)];
    splat(x, y, (.13 + magnitude * 1.05) * dim, .36 + magnitude * .55, color);
    if (magnitude > .72) splat(x, y, .12 * dim, 3.2, color);
  }

  for (var i = 0; i < 2100; i++) {
    star(random.nextDouble() * width, random.nextDouble() * 700);
  }
  for (var i = 0; i < 5200; i++) {
    // Box-Muller: a normal spread across the band.
    final spread =
        math.sqrt(-2 * math.log(1 - random.nextDouble())) *
        math.cos(2 * math.pi * random.nextDouble());
    final along = random.nextDouble() * 900 - 100, across = spread * 55;
    star(
      _bandX + along * _dirX - across * _dirY,
      _bandY + along * _dirY + across * _dirX,
    );
  }
}
