import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/persian_digits.dart';
import '../../../core/widgets/coin_icon.dart';
import '../../../core/widgets/keycap.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/game_state.dart';
import 'bottom_tray.dart';

const _white = Color(0xFFFFFFFF);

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
  Widget build(BuildContext context) => BottomTray(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      // As tall as the three keyboard rows, so the board does not move.
      child: SizedBox(
        height: 182,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.outOfGuesses,
              textAlign: TextAlign.center,
              style: AppText.display(size: 28, color: _white),
            ),
            const SizedBox(height: 8),
            Text(
              Strings.answerStillHidden,
              textAlign: TextAlign.center,
              style: AppText.ui(
                size: 13,
                color: const Color.fromRGBO(255, 255, 255, .78),
              ),
            ),
            const SizedBox(height: 18),
            if (state.canBuyExtraGuess) ...[
              _ExtraGuessButton(
                cost: state.extraGuessCost,
                affordable: state.coins >= state.extraGuessCost,
                onTap: onExtraGuess,
              ),
              const SizedBox(height: 14),
            ],
            _RestartButton(onTap: onRestart),
          ],
        ),
      ),
    ),
  );
}

/// Dimmed when the player cannot afford it; tapping then says what it costs.
class _ExtraGuessButton extends StatelessWidget {
  const _ExtraGuessButton({
    required this.cost,
    required this.affordable,
    required this.onTap,
  });

  final int cost;
  final bool affordable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    label: Strings.extraGuessFor(cost),
    onTap: onTap,
    child: Opacity(
      opacity: affordable ? 1 : .5,
      child: Keycap(
        height: 54,
        radius: 16,
        color: AppColors.coral,
        edge: AppColors.coralEdge,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Text(
              Strings.extraGuess,
              style: AppText.display(size: 23, color: _white),
            ),
            const SizedBox(width: 6),
            Text(
              cost.fa,
              style: AppText.ui(
                size: 18,
                weight: FontWeight.w900,
                color: _white,
              ),
            ),
            const CoinIcon(size: 26),
          ],
        ),
      ),
    ),
  );
}

class _RestartButton extends StatelessWidget {
  const _RestartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    label: Strings.restart,
    onTap: onTap,
    child: Keycap(
      height: 46,
      radius: 14,
      color: AppColors.ivory,
      edge: AppColors.ivoryEdge,
      child: Text(
        Strings.restart,
        style: AppText.display(size: 20, color: AppColors.ink),
      ),
    ),
  );
}
