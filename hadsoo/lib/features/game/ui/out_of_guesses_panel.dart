import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/utils/persian_digits.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../core/widgets/dusk_sheet.dart';
import '../../../core/widgets/paper_button.dart';
import '../../../core/widgets/quiet_button.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/game_state.dart';
import 'game_keyboard.dart';

/// Takes the keyboard's place once the guesses run out. The answer stays
/// hidden: the player buys one more guess or starts the level over.
class OutOfGuessesPanel extends StatelessWidget {
  const OutOfGuessesPanel({
    super.key,
    required this.state,
    required this.onExtraGuess,
    required this.onRestart,
  });

  final GameState state;
  final VoidCallback onExtraGuess;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final canBuy = state.canBuyExtraGuess;
    return DuskSheet(
      padding: GameKeyboard.sheetPadding(context),
      // As tall as the three keyboard rows, so the board does not move.
      child: SizedBox(
        height: GameKeyboard.keysHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              const _Heading(),
              if (canBuy)
                Tappable(
                  label: Strings.extraGuessFor(state.extraGuessCost),
                  onTap: onExtraGuess,
                  // Dimmed when the player cannot afford it; tapping then
                  // says what it costs.
                  child: Opacity(
                    opacity: state.coins >= state.extraGuessCost ? 1 : .4,
                    child: PaperButton(
                      Strings.extraGuess,
                      trailing: _Price(state.extraGuessCost),
                    ),
                  ),
                ),
              Tappable(
                label: Strings.restart,
                onTap: onRestart,
                child: canBuy
                    ? const QuietButton(Strings.restart)
                    : const PaperButton(Strings.restart),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) => Column(
    spacing: 2,
    children: [
      Text(
        Strings.outOfGuesses,
        style: AppText.night(21, weight: FontWeight.w800),
      ),
      Text(
        Strings.answerStillHidden,
        style: AppText.night(12, color: NightColors.muted),
      ),
    ],
  );
}

class _Price extends StatelessWidget {
  const _Price(this.cost);

  final int cost;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Text(
        cost.fa,
        style: AppText.night(
          15,
          color: NightColors.paperInk,
          weight: FontWeight.w800,
        ),
      ),
      const BrassCoin(),
    ],
  );
}
