import 'package:flutter/widgets.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/utils/keyframes.dart';

/// Timing of the level-complete sequence, in seconds: the winning row flips
/// and hops, the board gives way to the sky, the earned stars and the level's
/// star in the constellation light up, and the coins fly to the counter.
abstract final class WinTimeline {
  static const duration = 6.9;

  /// Delay between tiles of the winning row.
  static const tileStagger = .12;
  static const starStagger = .3;
  static const coinStagger = .09;

  /// Time the winning row finishes turning edge-on and shows its new color.
  static const flipMid = .405;

  /// The reward and the next-level button are there; the button works.
  static const sheetDone = 4.6;

  /// The coins start flying; the design's flight keyframes are shifted by it.
  static const _coinsAt = 1.2;

  static const _flip = [
    Kf.pct(2.7, 0),
    Kf.pct(5.3, 90),
    Kf.pct(5.4, 90),
    Kf.pct(8, 0),
  ];
  static const _hop = [Kf.pct(13.3, 0), Kf.pct(15.3, 1), Kf.pct(17.3, 0)];

  /// Degrees the tile is turned around its horizontal axis.
  static double flipDegrees(double t, int tile) =>
      sampleKeyframes(t, _flip, delay: tile * tileStagger);

  /// 0..1 while the tile hops and glows.
  static double hop(double t, int tile) =>
      sampleKeyframes(t, _hop, delay: tile * tileStagger);

  /// The board, the hint chip and the keyboard fade away once the row hopped.
  static double playOpacity(double t) =>
      sampleKeyframes(t, const [Kf(2.1, 1), Kf(2.7, 0)]);

  static double skyOpacity(double t) =>
      sampleKeyframes(t, const [Kf(2.3, 0), Kf(2.9, 1)]);

  /// Heading and solved word rise in one after another.
  static double riseOpacity(double t, int step) => sampleKeyframes(t, const [
    Kf(2.5, 0),
    Kf(3, 1),
  ], delay: step * .1);
  static double riseDy(double t, int step) => sampleKeyframes(t, const [
    Kf(2.5, 14),
    Kf(3, 0),
  ], delay: step * .1);

  /// An earned star drops in and settles; its bell rings as it lands.
  static double starOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf(3.1, 0),
    Kf(3.3, 1),
  ], delay: i * starStagger);
  static double starScale(double t, int i) => sampleKeyframes(t, const [
    Kf(3.1, 2),
    Kf(3.35, .9),
    Kf(3.5, 1.12),
    Kf(3.6, 1),
  ], delay: i * starStagger);
  static double starLanding(int i) => 3.35 + i * starStagger;

  /// 0..1: the new star of the constellation lights and its link is drawn.
  static double ignition(double t) =>
      sampleKeyframes(t, const [Kf(3.4, 0, Curves.linear), Kf(4.2, 1)]);

  /// The reward and the button rise from the bottom edge.
  static double sheetOpacity(double t) =>
      sampleKeyframes(t, const [Kf(4.1, 0), Kf(4.6, 1)]);
  static double sheetDy(double t) =>
      sampleKeyframes(t, const [Kf(4.1, 40), Kf(4.6, 0)]);

  /// Coins to fly: two per star.
  static int flights(int stars) => stars * 2;

  /// Angle (radians) a coin first bursts out to, fanned over the upper arc.
  static double burstAngle(int i, int flights) =>
      (flights == 1 ? 270 : 200 + 140 * i / (flights - 1)) * 3.1415926535 / 180;

  static double coinDx(double t, int i, double burstX, double targetX) =>
      sampleKeyframes(t, [
        const Kf.pct(42.7, 0),
        Kf.pct(46, burstX, const Cubic(.55, 0, .85, .45)),
        Kf.pct(55.3, targetX),
      ], delay: _coinsAt + i * coinStagger);
  static double coinDy(double t, int i, double burstY, double targetY) =>
      sampleKeyframes(t, [
        const Kf.pct(42.7, 0),
        Kf.pct(46, burstY, const Cubic(.15, .7, .35, 1)),
        Kf.pct(55, targetY),
        Kf.pct(55.6, targetY),
      ], delay: _coinsAt + i * coinStagger);
  static double coinScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(42.7, .3),
    Kf.pct(46, 1.15),
    Kf.pct(55, .7),
    Kf.pct(55.6, .5),
  ], delay: _coinsAt + i * coinStagger);
  static double coinOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(42.7, 0),
    Kf.pct(44, 1),
    Kf.pct(55, 1),
    Kf.pct(55.6, 0),
  ], delay: _coinsAt + i * coinStagger);

  static double landingTime(int i) => 55.4 * .075 + _coinsAt + i * coinStagger;

  /// How many coins have reached the counter.
  static int landed(double t, int flights) {
    var n = 0;
    for (var i = 0; i < flights; i++) {
      if (t >= landingTime(i)) n++;
    }
    return n;
  }

  static double ringOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(55.2, 0),
    Kf.pct(55.6, .95),
    Kf.pct(58.5, 0),
  ], delay: _coinsAt + i * coinStagger);
  static double ringScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(55.2, .5),
    Kf.pct(55.6, .7),
    Kf.pct(58.5, 1.9),
  ], delay: _coinsAt + i * coinStagger);

  static double pillScale(double t) => sampleKeyframes(t, const [
    Kf.pct(55, 1),
    Kf.pct(55.9, 1.14),
    Kf.pct(56.5, 1),
    Kf.pct(57.1, 1.14),
    Kf.pct(57.7, 1),
    Kf.pct(58.3, 1.14),
    Kf.pct(58.9, 1),
    Kf.pct(59.5, 1.14),
    Kf.pct(60.1, 1),
    Kf.pct(60.7, 1.14),
    Kf.pct(61.3, 1),
    Kf.pct(61.9, 1.18),
    Kf.pct(63, 1),
  ], delay: _coinsAt);

  static double floatOpacity(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, 0),
    Kf.pct(63, 1),
    Kf.pct(71, 1),
    Kf.pct(75, 0),
  ], delay: _coinsAt);
  static double floatDy(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, 8),
    Kf.pct(63, 0),
    Kf.pct(64.5, 0),
    Kf.pct(71, -8),
    Kf.pct(75, -18),
  ], delay: _coinsAt);
  static double floatScale(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, .7),
    Kf.pct(63, 1.12),
    Kf.pct(64.5, 1),
  ], delay: _coinsAt);

  /// The sounds of the sequence for a win worth [stars], as (second, sound):
  /// the fanfare as the sky appears, a bell per star and a chime per coin
  /// landing in the counter.
  static List<(double, Sfx)> cues(int stars) => [
    (2.3, Sfx.win),
    for (var i = 0; i < stars; i++) (starLanding(i), Sfx.star(i)),
    for (var i = 0; i < flights(stars); i++) (landingTime(i), Sfx.coin),
  ];
}
