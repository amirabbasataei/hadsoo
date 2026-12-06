import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/spark_star.dart';
import '../cubit/game_state.dart';

/// Guess progress on one side, the stars still reachable on the other.
class StatusRow extends StatelessWidget {
  const StatusRow({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 52),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          state.status == GameStatus.won
              ? Strings.guessesUsed(state.guesses.length, state.maxGuesses)
              : Strings.guessesLeft(state.guessesLeft),
          style: AppText.night(12, color: NightColors.muted),
        ),
        Semantics(
          label: Strings.maxStars(state.maxStars),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              for (var i = 0; i < 3; i++) SparkStar(lit: i < state.maxStars),
            ],
          ),
        ),
      ],
    ),
  );
}
