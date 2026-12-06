import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';
import 'svg_icon.dart';
import 'tappable.dart';

/// An icon in a small circle of smoked glass.
class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {super.key});

  final SvgIconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: NightColors.glass,
      border: Border.all(color: NightColors.hairline),
    ),
    child: SvgIcon(icon, size: 17, color: NightColors.ink, strokeWidth: 1.6),
  );
}

/// A [RoundIcon] as a button, with a touch area [margin] wider on every side.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  static const margin = 4.0;

  final SvgIconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tappable(
    label: label,
    onTap: onPressed,
    child: Padding(
      padding: const EdgeInsets.all(margin),
      child: RoundIcon(icon),
    ),
  );
}
