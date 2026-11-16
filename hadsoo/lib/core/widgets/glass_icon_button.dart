import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import 'outer_shadow.dart';
import 'svg_icon.dart';

/// Round translucent button used in the top bar.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.iconSize,
    required this.strokeWidth,
    this.roundCaps = true,
    this.onPressed,
  });

  final SvgIconData icon;
  final String label;
  final double iconSize;
  final double strokeWidth;
  final bool roundCaps;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onPressed,
      child: CustomPaint(
        painter: const OuterShadowPainter(
          radius: 22,
          shadows: [
            BoxShadow(
              color: AppColors.shadow,
              offset: Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        ),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.glassFill,
            border: Border.all(color: AppColors.glassBorder, width: 1.5),
          ),
          child: SvgIcon(
            icon,
            size: iconSize,
            color: const Color(0xFFFFFFFF),
            strokeWidth: strokeWidth,
            roundCaps: roundCaps,
          ),
        ),
      ),
    ),
  );
}
