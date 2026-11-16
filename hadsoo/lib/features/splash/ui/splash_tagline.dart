import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/sparkle.dart';
import 'glass_box.dart';

/// The line under the wordmark, between two small gold sparkles.
class SplashTagline extends StatelessWidget {
  const SplashTagline({super.key});

  static const _star = CustomPaint(
    size: Size.square(12),
    painter: SparklePainter(6, 4 / 3, color: AppColors.gold),
  );

  @override
  Widget build(BuildContext context) => GlassBox(
    height: 40,
    radius: 20,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    fill: AppColors.pillFill,
    border: const Color.fromRGBO(255, 211, 107, .45),
    shadow: const BoxShadow(
      color: Color.fromRGBO(8, 4, 32, .35),
      offset: Offset(0, 8),
      blurRadius: 20,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        _star,
        Text(
          Strings.splashTagline,
          softWrap: false,
          style: AppText.ui(
            size: 16,
            weight: FontWeight.w800,
            color: const Color(0xFFFFF3E6),
          ),
        ),
        _star,
      ],
    ),
  );
}
