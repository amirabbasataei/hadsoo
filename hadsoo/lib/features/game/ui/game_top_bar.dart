import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/glass_icon_button.dart';

/// Back, title, hint, stats and settings buttons, then the coin pill.
class GameTopBar extends StatelessWidget {
  const GameTopBar({super.key, required this.coinPill, required this.onHint});

  final Widget coinPill;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        spacing: 6,
        children: [
          const GlassIconButton(
            icon: AppIcons.back,
            label: Strings.back,
            iconSize: 22,
            strokeWidth: 2.4,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                Strings.gameTitle,
                maxLines: 1,
                style: AppText.display(
                  size: 23,
                  height: 1.3,
                  color: const Color(0xFFFFFFFF),
                  shadows: const [
                    Shadow(color: Color(0xFF1B1150), offset: Offset(0, 2)),
                    Shadow(
                      color: Color.fromRGBO(255, 190, 150, .45),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
            ),
          ),
          GlassIconButton(
            icon: AppIcons.hint,
            label: Strings.hint,
            iconSize: 21,
            strokeWidth: 2.2,
            onPressed: onHint,
          ),
          const GlassIconButton(
            icon: AppIcons.stats,
            label: Strings.stats,
            iconSize: 21,
            strokeWidth: 2.6,
          ),
          const GlassIconButton(
            icon: AppIcons.settings,
            label: Strings.settings,
            iconSize: 21,
            strokeWidth: 2,
            roundCaps: false,
          ),
          coinPill,
        ],
      ),
    ),
  );
}
