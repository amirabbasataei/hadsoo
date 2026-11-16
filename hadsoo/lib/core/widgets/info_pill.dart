import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Dark translucent capsule used for the level and guess indicators.
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.padding,
    required this.spacing,
    required this.children,
  });

  final EdgeInsetsGeometry padding;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    height: 32,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.pillFill,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.pillBorder),
    ),
    child: DefaultTextStyle(
      style: AppText.ui(size: 13, color: const Color(0xFFFFFFFF)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: children,
      ),
    ),
  );
}
