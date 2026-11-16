import 'package:flutter/animation.dart';

import '../../../core/utils/keyframes.dart';

/// Timing of the splash, in seconds since it starts. Every number comes from
/// the keyframes of the design's splash artboard.
abstract final class SplashTimeline {
  static const loaderStart = 1.3;
  static const loaderPeriod = 4.0;

  /// The loader's first pass is done: every tile has filled, the label reads
  /// 100 % and the last tile has finished its hop (82 % of the loop). The
  /// design does not say when to leave the splash; this is the first moment the
  /// loader is complete, and the only number to change to shorten it.
  static const handoff = loaderStart + .82 * loaderPeriod;

  // The wordmark pops in (spPop), then floats (spBob).
  static const _pop = Cubic(.3, 1.4, .5, 1);
  static const _popDelay = .15;
  static const _bobDelay = 1.1;

  static double popOpacity(double t) => sampleKeyframes(t, const [
    Kf(0, 0, _pop),
    Kf(.54, 1, _pop),
    Kf(.9, 1),
  ], delay: _popDelay);
  static double popScale(double t) => sampleKeyframes(t, const [
    Kf(0, .4, _pop),
    Kf(.54, 1.08, _pop),
    Kf(.72, .97, _pop),
    Kf(.9, 1),
  ], delay: _popDelay);
  static double popDy(double t) => sampleKeyframes(t, const [
    Kf(0, 30, _pop),
    Kf(.54, -4, _pop),
    Kf(.72, 0, _pop),
    Kf(.9, 0),
  ], delay: _popDelay);

  /// 0 -> 1 -> 0 every [period] seconds, easing in and out; 0 before [delay].
  static double wave(double t, double period, [double delay = 0]) {
    final s = t - delay;
    if (s < 0) return 0;
    final p = (s % period) / period;
    return Curves.easeInOut.transform(p < .5 ? p * 2 : (1 - p) * 2);
  }

  static double bobDy(double t) => -6 * wave(t, 3.2, _bobDelay);

  /// The gold sparkle on the wordmark (spSpark).
  static double sparkScale(double t) => 1 + .25 * wave(t, 2.4);
  static double sparkDegrees(double t) => 45 * wave(t, 2.4);

  static double haloOpacity(double t) => .75 + .25 * wave(t, 4);
  static double haloScale(double t) => 1 + .07 * wave(t, 4);

  /// The light rays turn once every 30 s.
  static double raysDegrees(double t) => t / 30 * 360;

  /// The tagline and the loader rise in (spRise).
  static double riseOpacity(double t, double delay) => sampleKeyframes(
    t,
    const [Kf(0, 0, Curves.easeOut), Kf(.6, 1)],
    delay: delay,
  );
  static double riseDy(double t, double delay) => sampleKeyframes(t, const [
    Kf(0, 14, Curves.easeOut),
    Kf(.6, 0),
  ], delay: delay);
  static const taglineDelay = .9;
  static const loaderDelay = 1.1;

  // A shooting star (spShoot) loops forever after its first delay. Its
  // keyframes are sampled in percent of the loop.
  static const _ease = Cubic(.42, 0, 1, 1);

  static double _shootPercent(double t, double period, double delay) =>
      ((t - delay) % period) / period * 100;

  static double shootX(double t, double period, double delay) =>
      sampleKeyframes(_shootPercent(t, period, delay), const [
        Kf(0, -40, _ease),
        Kf(62, -40, _ease),
        Kf(80, 280, _ease),
        Kf(100, 280),
      ]);
  static double shootOpacity(double t, double period, double delay) => t < delay
      ? 0
      : sampleKeyframes(_shootPercent(t, period, delay), const [
          Kf(0, 0, _ease),
          Kf(62, 0, _ease),
          Kf(66, 1, _ease),
          Kf(80, 0, _ease),
          Kf(100, 0),
        ]);

  // The loader loops every 4 s. Its keyframes are in percent of the loop and
  // linear. Tile i starts flipping at 6 + 13 i %, and hops at 68 + 2 i %.

  /// Where the loader is in its loop (0-100); it rests at 0 until it starts.
  static double cycle(double t) => t < loaderStart
      ? 0
      : ((t - loaderStart) % loaderPeriod) / loaderPeriod * 100;

  static double _loader(double t, List<(double, double)> points) =>
      sampleKeyframes(cycle(t), [
        for (final (at, value) in points) Kf(at, value, Curves.linear),
      ]);

  /// 0 for an empty slot, 1 for a filled mint tile.
  static double tileFill(double t, int i) {
    final a = 6 + 13.0 * i;
    return _loader(t, [
      (0, 0),
      (a + 3, 0),
      (a + 3.1, 1),
      (93, 1),
      (96, 0),
      (100, 0),
    ]);
  }

  /// Degrees the tile is turned around its horizontal axis.
  static double tileFlip(double t, int i) {
    final a = 6 + 13.0 * i;
    return _loader(t, [
      (0, 0),
      (a, 0),
      (a + 3, 90),
      (a + 3.1, 90),
      (a + 6, 0),
      (100, 0),
    ]);
  }

  /// How far the tile is lifted, in logical pixels.
  static double tileLift(double t, int i) {
    final h = 68 + 2.0 * i;
    return _loader(t, [(0, 0), (h, 0), (h + 3, 10), (h + 6, 0), (100, 0)]);
  }

  /// The percentage the label shows: it steps in fifths as tiles fill.
  static int progress(double t) {
    final p = cycle(t);
    if (p < 12 || p >= 96) return 0;
    if (p < 25) return 20;
    if (p < 38) return 40;
    if (p < 51) return 60;
    if (p < 64) return 80;
    return 100;
  }
}
