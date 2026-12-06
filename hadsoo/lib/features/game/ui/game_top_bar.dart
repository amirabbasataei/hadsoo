import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/round_icon.dart';

/// Back button, level name, hint button and the coin badge.
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.level,
    required this.coinBadge,
    required this.onBack,
    required this.onHint,
  });

  final int level;
  final Widget coinBadge;
  final VoidCallback onBack;
  final VoidCallback onHint;

  static const height = 36 + 2 * RoundIconButton.margin;

  /// Space between the end edge of the screen and the coin badge.
  static const endPadding = 20.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Padding(
      // The buttons bring their own margin.
      padding: const EdgeInsetsDirectional.only(
        start: 20 - RoundIconButton.margin,
        end: endPadding,
      ),
      child: Row(
        spacing: 10 - RoundIconButton.margin,
        children: [
          RoundIconButton(icon: AppIcons.back, label: Strings.back, onPressed: onBack),
          Expanded(
            child: Text(
              Strings.level(level),
              maxLines: 1,
              style: AppText.night(20, weight: FontWeight.w600),
            ),
          ),
          RoundIconButton(
            icon: AppIcons.hint,
            label: Strings.hint,
            onPressed: onHint,
          ),
          coinBadge,
        ],
      ),
    ),
  );
}
