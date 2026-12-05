import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/persian_digits.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/coin_pill.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sky_background.dart';
import '../cubit/game_state.dart';
import 'category_chip.dart';
import 'flying_coins.dart';
import 'game_board.dart';
import 'game_keyboard.dart';
import 'game_top_bar.dart';
import 'level_bar.dart';
import 'level_complete_panel.dart';
import 'out_of_guesses_panel.dart';
import 'win_timeline.dart';

/// The whole game screen for a given [state]. While a level is won, [sequence]
/// (seconds) drives the level-complete animation.
class GameScreen extends StatelessWidget {
  const GameScreen({
    super.key,
    required this.state,
    this.sequence,
    required this.onLetter,
    required this.onDelete,
    required this.onSubmit,
    required this.onHint,
    required this.onShowCategory,
    required this.onNext,
    required this.onExtraGuess,
    required this.onRestart,
  });

  final GameState state;
  final Animation<double>? sequence;
  final ValueChanged<String> onLetter;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;
  final VoidCallback onHint;
  final VoidCallback onShowCategory;
  final VoidCallback onNext;
  final VoidCallback onExtraGuess;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final top = math.max(insets.top, 32.0);
    final reward = state.reward;
    final seq = state.status == GameStatus.won && reward != null
        ? sequence
        : null;
    final panelTop = top + 182;

    return DefaultTextStyle(
      style: AppText.ui(size: 14, color: const Color(0xFFFFFFFF)),
      child: ColoredBox(
        color: AppColors.skyBase,
        child: Stack(
          children: [
            const Positioned.fill(child: SkyBackground()),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: top + 60),
                LevelBar(state: state),
                SizedBox(
                  height: 52,
                  child: Center(
                    child: state.message == null
                        ? null
                        : AppToast(_messageText(state)),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      // An extra row or a short screen shrinks the board to
                      // leave room for the chip under it.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: GameBoard(state: state, sequence: seq),
                        ),
                      ),
                      // The win panel shows the word, so the hint is over.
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
            ),
            if (seq != null)
              Positioned.fill(
                child: SequenceBuilder(
                  sequence: seq,
                  builder: (context, t) => IgnorePointer(
                    child: Opacity(
                      opacity: WinTimeline.dim(t),
                      child: const ColoredBox(color: AppColors.dim),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: top,
              left: 0,
              right: 0,
              child: GameTopBar(coinPill: _coinPill(seq), onHint: onHint),
            ),
            if (seq != null && reward != null) ...[
              Positioned(
                top: top + 66,
                left: 14,
                child: SequenceBuilder(
                  sequence: seq,
                  builder: (context, t) => IgnorePointer(
                    child: Fx(
                      opacity: WinTimeline.floatOpacity(t),
                      dy: WinTimeline.floatDy(t),
                      scale: WinTimeline.floatScale(t),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '+${reward.coins.fa}',
                          style: AppText.display(
                            size: 26,
                            color: AppColors.gold,
                            shadows: const [
                              Shadow(
                                color: Color(0xFF7A3E06),
                                offset: Offset(0, 2),
                              ),
                              Shadow(
                                color: Color.fromRGBO(255, 200, 90, .6),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: panelTop,
                left: 30,
                right: 30,
                child: LevelCompletePanel(
                  sequence: seq,
                  level: state.level,
                  word: state.answer,
                  guesses: state.guesses.length,
                  reward: reward,
                  onNext: onNext,
                ),
              ),
              Positioned.fill(
                child: FlyingCoins(
                  sequence: seq,
                  flights: WinTimeline.flights(reward.stars),
                  start: Offset(
                    MediaQuery.sizeOf(context).width / 2 - 66,
                    panelTop + levelCompleteCoinOffset,
                  ),
                  target: Offset(30, top + 30),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _messageText(GameState s) => switch (s.message!) {
    GameMessage.notEnoughLetters => Strings.notEnoughLetters,
    GameMessage.notInWordList => Strings.notInWordList,
    GameMessage.notEnoughCoins => Strings.notEnoughCoins(s.hintCost),
    GameMessage.noMoreHints => Strings.noMoreHints,
    GameMessage.notEnoughCoinsForExtraGuess =>
      Strings.notEnoughCoinsForExtraGuess(s.extraGuessCost),
  };

  /// The counter, animated while coins land during the win sequence.
  Widget _coinPill(Animation<double>? seq) {
    final reward = state.reward;
    if (seq == null || reward == null) return CoinPill(coins: state.coins);
    final flights = WinTimeline.flights(reward.stars);
    final before = state.coins - reward.coins;
    return SequenceBuilder(
      sequence: seq,
      builder: (context, t) => CoinPill(
        coins:
            before + reward.coins * WinTimeline.landed(t, flights) ~/ flights,
        scale: WinTimeline.pillScale(t),
        rings: [
          for (var i = 0; i < flights; i++)
            CoinRing(
              opacity: WinTimeline.ringOpacity(t, i),
              scale: WinTimeline.ringScale(t, i),
            ),
        ],
      ),
    );
  }
}
