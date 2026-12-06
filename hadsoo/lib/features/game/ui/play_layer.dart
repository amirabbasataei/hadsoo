import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/widgets/app_toast.dart';
import '../cubit/game_state.dart';
import 'category_chip.dart';
import 'game_board.dart';
import 'game_keyboard.dart';
import 'out_of_guesses_panel.dart';
import 'status_row.dart';

/// Status, board, hint chip and keyboard, or the panel that replaces the
/// keyboard once the guesses run out. [top] is where the top bar starts.
class PlayLayer extends StatelessWidget {
  const PlayLayer({
    super.key,
    required this.state,
    required this.sequence,
    required this.top,
    required this.onLetter,
    required this.onDelete,
    required this.onSubmit,
    required this.onShowCategory,
    required this.onExtraGuess,
    required this.onRestart,
  });

  final GameState state;

  /// Drives the winning row of the board while the level is won.
  final Animation<double>? sequence;
  final double top;
  final ValueChanged<String> onLetter;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;
  final VoidCallback onShowCategory;
  final VoidCallback onExtraGuess;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: top + 50),
      // A message takes the status row's place while it shows.
      SizedBox(
        height: 36,
        child: state.message == null
            ? StatusRow(state: state)
            : Center(child: AppToast(_messageText(state))),
      ),
      const SizedBox(height: 22),
      Expanded(
        child: Column(
          children: [
            // An extra row, a long word or a small screen shrinks the board
            // to leave room for the chip under it.
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GameBoard(state: state, sequence: sequence),
                ),
              ),
            ),
            // Once the word is solved the hint is over.
            Visibility(
              visible: state.status != GameStatus.won,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: CategoryChip(
                category: state.category,
                shown: state.categoryShown,
                onShow: onShowCategory,
              ),
            ),
          ],
        ),
      ),
      if (state.status == GameStatus.lost)
        OutOfGuessesPanel(
          state: state,
          onExtraGuess: onExtraGuess,
          onRestart: onRestart,
        )
      else
        GameKeyboard(
          keyStates: state.keyStates,
          onLetter: onLetter,
          onDelete: onDelete,
          onSubmit: onSubmit,
        ),
    ],
  );

  String _messageText(GameState s) => switch (s.message!) {
    GameMessage.notEnoughLetters => Strings.notEnoughLetters,
    GameMessage.notInWordList => Strings.notInWordList,
    GameMessage.notEnoughCoins => Strings.notEnoughCoins(s.hintCost),
    GameMessage.noMoreHints => Strings.noMoreHints,
    GameMessage.notEnoughCoinsForExtraGuess =>
      Strings.notEnoughCoinsForExtraGuess(s.extraGuessCost),
  };
}
