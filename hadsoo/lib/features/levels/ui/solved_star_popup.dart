import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/spark_star.dart';

/// What a solved star remembers: its level, the word and the stars earned.
class SolvedStarPopup extends StatelessWidget {
  const SolvedStarPopup({
    super.key,
    required this.level,
    required this.word,
    required this.stars,
  });

  final int level;
  final String word;
  final int stars;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '${Strings.level(level)}، $word، ${Strings.earnedStars(stars)}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
      decoration: BoxDecoration(
        color: NightColors.smoke,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NightColors.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(
            Strings.level(level),
            style: AppText.night(13, color: NightColors.muted),
          ),
          Text(word, style: AppText.night(28, weight: FontWeight.w800)),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++) SparkStar(lit: i < stars, size: 22),
            ],
          ),
        ],
      ),
    ),
  );
}
