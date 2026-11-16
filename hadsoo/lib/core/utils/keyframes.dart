import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';

/// The easing the design uses between keyframes: cubic-bezier(.4, 0, .3, 1).
const designCurve = Cubic(.4, 0, .3, 1);

/// One keyframe of a design animation. [t] is in seconds; [curve] eases the
/// segment that starts at this keyframe.
class Kf {
  const Kf(this.t, this.value, [this.curve]);

  /// A keyframe given as a percentage of the design's 7.5 s demo timeline.
  const Kf.pct(double percent, this.value, [this.curve]) : t = percent * 0.075;

  final double t;
  final double value;
  final Curve? curve;
}

/// Value of an animated property at [seconds] (minus [delay]); holds the first
/// and last values outside the keyframe range, like `animation-fill-mode: both`.
double sampleKeyframes(double seconds, List<Kf> frames, {double delay = 0}) {
  final s = seconds - delay;
  if (s <= frames.first.t) return frames.first.value;
  for (var i = 1; i < frames.length; i++) {
    final a = frames[i - 1];
    final b = frames[i];
    if (s < b.t) {
      final span = b.t - a.t;
      final f = span <= 0 ? 1.0 : (s - a.t) / span;
      return lerpDouble(
        a.value,
        b.value,
        (a.curve ?? designCurve).transform(f),
      )!;
    }
  }
  return frames.last.value;
}
