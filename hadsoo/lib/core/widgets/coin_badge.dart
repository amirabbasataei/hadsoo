import 'package:flutter/widgets.dart';

import '../strings.dart';
import '../theme/app_text.dart';
import '../theme/night_colors.dart';
import '../utils/persian_digits.dart';
import 'glass_pill.dart';

/// A plain struck coin in muted brass.
class BrassCoin extends StatelessWidget {
  const BrassCoin({super.key, this.diameter = size});

  static const size = 15.0;

  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [NightColors.coinLight, NightColors.coinDark],
      ),
    ),
    child: Container(
      width: diameter * .6,
      height: diameter * .6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: NightColors.coinStamp),
      ),
    ),
  );
}

/// A halo that expands from the coin when a coin lands.
class CoinRing {
  const CoinRing({required this.opacity, required this.scale});

  final double opacity;
  final double scale;
}

/// Coin balance in the top bar. [scale] and [rings] let the caller animate it
/// while coins fly in.
class CoinBadge extends StatelessWidget {
  const CoinBadge(
    this.coins, {
    super.key,
    this.scale = 1,
    this.rings = const [],
  });

  final int coins;
  final double scale;
  final List<CoinRing> rings;

  static const height = 36.0;

  /// From the end edge of the badge to the centre of its coin.
  static const coinCentre = 13 + BrassCoin.size / 2;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: Strings.coins(coins),
    excludeSemantics: true,
    child: Transform.scale(
      scale: scale,
      child: GlassPill(
        height: height,
        padding: 12,
        child: Row(
          spacing: 8,
          children: [
            Text(coins.fa, style: AppText.night(14, weight: FontWeight.w600)),
            Stack(
              clipBehavior: Clip.none,
              children: [
                const BrassCoin(),
                for (final ring in rings)
                  Positioned.fill(
                    child: Opacity(
                      opacity: ring.opacity,
                      child: Transform.scale(
                        // The rings start out wider than the coin.
                        scale: ring.scale * 1.8,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(
                              BorderSide(color: NightColors.brass),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
