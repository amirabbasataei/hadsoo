import 'package:flutter/widgets.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/utils/keyframes.dart';

/// Rebuilds [builder] with the current time (seconds) of a sequence.
class SequenceBuilder extends StatelessWidget {
  const SequenceBuilder({
    super.key,
    required this.sequence,
    required this.builder,
  });

  final Animation<double> sequence;
  final Widget Function(BuildContext context, double t) builder;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: sequence,
    builder: (context, _) => builder(context, sequence.value),
  );
}

/// Opacity plus translate / scale / rotate, the way the design's keyframes
/// animate most elements.
class Fx extends StatelessWidget {
  const Fx({
    super.key,
    this.opacity = 1,
    this.dx = 0,
    this.dy = 0,
    this.scale = 1,
    this.rotation = 0,
    required this.child,
  });

  final double opacity;
  final double dx;
  final double dy;
  final double scale;
  final double rotation;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity.clamp(0, 1),
    child: Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..rotateZ(rotation)
        ..scaleByDouble(scale, scale, 1, 1),
      child: child,
    ),
  );
}

/// Timing of the level-complete sequence, in seconds. Percentages are those of
/// the design's 7.5 s demo loop; the real sequence ends at about 5.6 s.
abstract final class WinTimeline {
  static const duration = 5.7;

  /// Delay between tiles of the winning row.
  static const tileStagger = .12;
  static const starStagger = .3;
  static const coinStagger = .09;

  /// Time the winning row finishes turning edge-on and shows its new color.
  static const flipMid = .405;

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

  static double dim(double t) =>
      sampleKeyframes(t, const [Kf.pct(19, 0), Kf.pct(23, 1)]);

  static double panelOpacity(double t) =>
      sampleKeyframes(t, const [Kf.pct(20, 0), Kf.pct(23.5, 1)]);
  static double panelDy(double t) => sampleKeyframes(t, const [
    Kf.pct(20, 60),
    Kf.pct(23.5, -6),
    Kf.pct(25.5, 2),
    Kf.pct(27, 0),
  ]);
  static double panelScale(double t) => sampleKeyframes(t, const [
    Kf.pct(20, .7),
    Kf.pct(23.5, 1.04),
    Kf.pct(25.5, .99),
    Kf.pct(27, 1),
  ]);

  static double raysOpacity(double t) =>
      sampleKeyframes(t, const [Kf.pct(22, 0), Kf.pct(28, 1)]);
  static double raysScale(double t) =>
      sampleKeyframes(t, const [Kf.pct(22, .4), Kf.pct(28, 1)]);

  static double starOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(26.7, 0),
    Kf.pct(30.7, 1),
  ], delay: i * starStagger);
  static double starDy(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(26.7, -160),
    Kf.pct(30.7, 0),
  ], delay: i * starStagger);
  static double starScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(26.7, 2.4),
    Kf.pct(30.7, .86),
    Kf.pct(32, 1.16),
    Kf.pct(33.3, 1),
  ], delay: i * starStagger);
  static double starDegrees(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(26.7, -140),
    Kf.pct(30.7, 6),
    Kf.pct(32, -3),
    Kf.pct(33.3, 0),
  ], delay: i * starStagger);
  static double burstOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(30.5, 0),
    Kf.pct(31, 1),
    Kf.pct(36, 0),
  ], delay: i * starStagger);
  static double burstScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(30.5, .3),
    Kf.pct(31, .6),
    Kf.pct(36, 1.8),
  ], delay: i * starStagger);

  /// Heading, solved word and reward rise in one after another.
  static double riseOpacity(double t, int step) => sampleKeyframes(t, const [
    Kf.pct(38.7, 0),
    Kf.pct(41.3, 1),
  ], delay: step * .06);
  static double riseDy(double t, int step) => sampleKeyframes(t, const [
    Kf.pct(38.7, 14),
    Kf.pct(41.3, 0),
  ], delay: step * .06);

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
      ], delay: i * coinStagger);
  static double coinDy(double t, int i, double burstY, double targetY) =>
      sampleKeyframes(t, [
        const Kf.pct(42.7, 0),
        Kf.pct(46, burstY, const Cubic(.15, .7, .35, 1)),
        Kf.pct(55, targetY),
        Kf.pct(55.6, targetY),
      ], delay: i * coinStagger);
  static double coinScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(42.7, .3),
    Kf.pct(46, 1.15),
    Kf.pct(55, .7),
    Kf.pct(55.6, .5),
  ], delay: i * coinStagger);
  static double coinOpacity(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(42.7, 0),
    Kf.pct(44, 1),
    Kf.pct(55, 1),
    Kf.pct(55.6, 0),
  ], delay: i * coinStagger);

  static double landingTime(int i) => 55.4 * .075 + i * coinStagger;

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
  ], delay: i * coinStagger);
  static double ringScale(double t, int i) => sampleKeyframes(t, const [
    Kf.pct(55.2, .5),
    Kf.pct(55.6, .7),
    Kf.pct(58.5, 1.9),
  ], delay: i * coinStagger);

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
  ]);

  static double floatOpacity(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, 0),
    Kf.pct(63, 1),
    Kf.pct(71, 1),
    Kf.pct(75, 0),
  ]);
  static double floatDy(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, 8),
    Kf.pct(63, 0),
    Kf.pct(64.5, 0),
    Kf.pct(71, -8),
    Kf.pct(75, -18),
  ]);
  static double floatScale(double t) => sampleKeyframes(t, const [
    Kf.pct(61.5, .7),
    Kf.pct(63, 1.12),
    Kf.pct(64.5, 1),
  ]);

  /// Buttons pop in; [step] 0 is the next-level button, 1 the share button.
  static double ctaOpacity(double t, int step) => sampleKeyframes(t, const [
    Kf.pct(62.7, 0),
    Kf.pct(65.3, 1),
  ], delay: step * .08);
  static double ctaDy(double t, int step) => sampleKeyframes(t, const [
    Kf.pct(62.7, 12),
    Kf.pct(65.3, 0),
  ], delay: step * .08);
  static double ctaScale(double t, int step) => sampleKeyframes(t, const [
    Kf.pct(62.7, .6),
    Kf.pct(65.3, 1.06),
    Kf.pct(66.7, 1),
  ], delay: step * .08);

  /// The sounds of the sequence for a win worth [stars], as (second, sound):
  /// the fanfare as the panel appears, a bell per star and a chime per coin
  /// landing in the counter.
  static List<(double, Sfx)> cues(int stars) => [
    (20 * .075, Sfx.win),
    for (var i = 0; i < stars; i++)
      (30.7 * .075 + i * starStagger, Sfx.star(i)),
    for (var i = 0; i < flights(stars); i++) (landingTime(i), Sfx.coin),
  ];

  /// Shine sweep across the next-level button, as a percentage of the shine's width.
  static double shine(double t) =>
      sampleKeyframes(t, const [Kf.pct(68, -160), Kf.pct(74, 220)]);
}
