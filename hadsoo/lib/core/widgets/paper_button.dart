import 'package:flutter/widgets.dart';

import '../theme/app_text.dart';
import '../theme/night_colors.dart';

/// The main button of the night-sky style: a slip of paper.
class PaperButton extends StatelessWidget {
  const PaperButton(this.text, {super.key, this.trailing});

  final String text;

  /// Shown after the text, such as a price.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightColors.paper,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 14,
      children: [
        Text(
          text,
          style: AppText.night(
            15,
            color: NightColors.paperInk,
            weight: FontWeight.w800,
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
