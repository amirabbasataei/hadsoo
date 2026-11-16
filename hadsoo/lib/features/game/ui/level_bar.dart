import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/info_pill.dart';
import '../../../core/widgets/star_icon.dart';
import '../../../core/widgets/svg_icon.dart';
import '../cubit/game_state.dart';

/// Level name on one side, guess progress and the star meter on the other.
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final playing = state.status != GameStatus.won;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            InfoPill(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              spacing: 7,
              children: [
                const SvgIcon(
                  AppIcons.moon,
                  size: 14,
                  color: Color(0xFFFFE9A8),
                  strokeWidth: 0,
                  filled: true,
                ),
                const Text(Strings.freePlay),
                const Opacity(opacity: .55, child: Text('·')),
                Text(Strings.level(state.level)),
              ],
            ),
            const Spacer(),
            if (playing)
              InfoPill(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 10),
                spacing: 8,
                children: [
                  _StarMeter(stars: state.maxStars),
                  Text(Strings.guessesLeft(state.guessesLeft)),
                ],
              )
            else
              InfoPill(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                spacing: 0,
                children: [
                  Text(
                    Strings.guessesUsed(state.guesses.length, state.maxGuesses),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Three stars; the ones still reachable are gold.
class _StarMeter extends StatelessWidget {
  const _StarMeter({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.maxStars(stars),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 1,
      children: [
        for (var i = 0; i < 3; i++)
          StarIcon(
            size: 16,
            style: i < stars ? StarStyle.meterGold : StarStyle.meterEmpty,
          ),
      ],
    ),
  );
}
