import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/keycap.dart';

/// The dark rounded panel at the bottom of the game screen.
class BottomTray extends StatelessWidget {
  const BottomTray({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(30.0, MediaQuery.paddingOf(context).bottom);
    return CustomPaint(
      foregroundPainter: const InsetShadowPainter(
        radius: 28,
        offsetY: 1,
        blur: 0,
        color: Color.fromRGBO(255, 255, 255, .14),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(6, 14, 6, bottom),
        decoration: const BoxDecoration(
          color: AppColors.keyboardTray,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: child,
      ),
    );
  }
}
