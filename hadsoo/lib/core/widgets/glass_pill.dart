import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// A capsule of smoked glass with a hairline border.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.height,
    required this.padding,
    required this.child,
    this.fill = NightColors.glass,
  });

  final double height;
  final double padding;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: EdgeInsets.symmetric(horizontal: padding),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(height / 2),
      border: Border.all(color: NightColors.hairline),
    ),
    // A row keeps the pill as narrow as its content.
    child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
  );
}
