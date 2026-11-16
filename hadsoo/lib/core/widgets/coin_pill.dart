import 'package:flutter/widgets.dart';

import '../strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/persian_digits.dart';
import 'coin_icon.dart';
import 'keycap.dart';

/// A halo that expands from the coin icon when a coin lands.
class CoinRing {
  const CoinRing({required this.opacity, required this.scale});

  final double opacity;
  final double scale;
}

/// Coin balance in the top bar. [scale] and [rings] let the caller animate it
/// while coins fly in.
class CoinPill extends StatelessWidget {
  const CoinPill({
    super.key,
    required this.coins,
    this.scale = 1,
    this.rings = const [],
  });

  final int coins;
  final double scale;
  final List<CoinRing> rings;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: Strings.coins(coins),
    excludeSemantics: true,
    child: Transform.scale(
      scale: scale,
      child: CustomPaint(
        foregroundPainter: const InsetShadowPainter(
          radius: 19,
          offsetY: 1,
          blur: 0,
          color: Color.fromRGBO(255, 255, 255, .18),
          inset: 2,
        ),
        child: Container(
          height: 38,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppColors.gold, width: 2),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF33277E), Color(0xFF1C1452)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(10, 5, 40, .4),
                offset: Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text(
                coins.fa,
                style: AppText.ui(
                  size: 16,
                  weight: FontWeight.w900,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
              SizedBox.square(
                dimension: 26,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const CoinIcon(size: 26),
                    for (final ring in rings)
                      Positioned(
                        left: -4,
                        top: -4,
                        child: Opacity(
                          opacity: ring.opacity,
                          child: Transform.scale(
                            scale: ring.scale,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(
                                  color: AppColors.goldLight,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
