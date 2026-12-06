import 'package:flutter/widgets.dart';

import '../theme/app_text.dart';
import '../theme/night_colors.dart';

/// The secondary button beside a [PaperButton]: an outline on the sky.
class QuietButton extends StatelessWidget {
  const QuietButton(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightColors.quietFill,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: NightColors.quietBorder),
    ),
    child: Text(text, style: AppText.night(15, weight: FontWeight.w600)),
  );
}
