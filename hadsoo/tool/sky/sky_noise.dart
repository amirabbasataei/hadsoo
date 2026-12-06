// Value noise and color helpers for the computed skies.
import 'dart:math' as math;

typedef Rgb = (double, double, double);

double hash(int x, int y) {
  var h = (x * 374761393 + y * 668265263) & 0x7fffffff;
  h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
  return ((h ^ (h >> 16)) & 0xffff) / 0xffff;
}

double ease(double t) => t * t * (3 - 2 * t);

double mix(double a, double b, double t) => a + (b - a) * t;

double valueNoise(double x, double y) {
  final ix = x.floor(), iy = y.floor();
  final fx = ease(x - ix), fy = ease(y - iy);
  return mix(
    mix(hash(ix, iy), hash(ix + 1, iy), fx),
    mix(hash(ix, iy + 1), hash(ix + 1, iy + 1), fx),
    fy,
  );
}

/// Layered noise in 0..1.
double fbm(double x, double y, [int octaves = 5]) {
  var sum = 0.0, amp = .5, scale = 1.0, total = 0.0;
  for (var o = 0; o < octaves; o++) {
    sum += amp * valueNoise(x * scale + o * 17.3, y * scale + o * 9.1);
    total += amp;
    amp *= .55;
    scale *= 2.07;
  }
  return sum / total;
}

double smoothStep(double from, double to, double v) =>
    ease(((v - from) / (to - from)).clamp(0, 1));

Rgb lerpRgb(Rgb a, Rgb b, double t) =>
    (mix(a.$1, b.$1, t), mix(a.$2, b.$2, t), mix(a.$3, b.$3, t));

double gauss(double v, double width) => math.exp(-(v * v) / (width * width));
