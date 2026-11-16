import 'package:flutter/widgets.dart';

import '../../../core/widgets/outer_shadow.dart';

/// A dark translucent box with a hairline border and a drop shadow that stays
/// outside the box, used for the tagline and the loader.
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.radius,
    required this.fill,
    required this.border,
    required this.shadow,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  final double radius;
  final Color fill;
  final Color border;
  final BoxShadow shadow;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: OuterShadowPainter(radius: radius, shadows: [shadow]),
    child: Container(
      width: width,
      height: height,
      padding: padding,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: child,
    ),
  );
}
