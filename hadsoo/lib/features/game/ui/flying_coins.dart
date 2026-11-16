import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/widgets/coin_icon.dart';
import '../../../core/widgets/sequence.dart';
import 'win_timeline.dart';

/// Coins that burst out of the reward and arc into the top-bar coin counter.
class FlyingCoins extends StatelessWidget {
  const FlyingCoins({
    super.key,
    required this.sequence,
    required this.flights,
    required this.start,
    required this.target,
  });

  final Animation<double> sequence;
  final int flights;

  /// Centre of the reward coin and of the counter's coin, in screen coordinates.
  final Offset start;
  final Offset target;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SequenceBuilder(
      sequence: sequence,
      builder: (context, t) => Stack(
        clipBehavior: Clip.none,
        children: [for (var i = 0; i < flights; i++) _coin(t, i)],
      ),
    ),
  );

  Widget _coin(double t, int i) {
    final angle = WinTimeline.burstAngle(i, flights);
    final burstX = (56 * math.cos(angle)).roundToDouble();
    final burstY = (56 * math.sin(angle)).roundToDouble();
    final delta = target - start;
    // The coin keeps turning (scaleX 1 -> .2 -> 1 every half second).
    final phase = ((t + .07 * i) / .5) % 1;
    final spin = 1 - .8 * (phase < .5 ? phase * 2 : (1 - phase) * 2);
    return Positioned(
      left: start.dx - 14,
      top: start.dy - 14,
      child: Fx(
        opacity: WinTimeline.coinOpacity(t, i),
        dx: WinTimeline.coinDx(t, i, burstX, delta.dx),
        dy: WinTimeline.coinDy(t, i, burstY, delta.dy),
        scale: WinTimeline.coinScale(t, i),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(spin, 1, 1),
          child: const CoinIcon(size: 28, highlight: false, glow: true),
        ),
      ),
    );
  }
}
