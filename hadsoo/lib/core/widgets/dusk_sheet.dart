import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// The smoked panel at the foot of a screen.
class DuskSheet extends StatelessWidget {
  const DuskSheet({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: const BoxDecoration(
      color: NightColors.sheet,
      border: Border(top: BorderSide(color: NightColors.hairline)),
    ),
    child: child,
  );
}
