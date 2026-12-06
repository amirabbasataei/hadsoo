import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/widgets/coin_badge.dart';
import '../../../core/widgets/round_icon.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sky_image.dart';
import '../cubit/game_state.dart';
import 'game_top_bar.dart';
import 'play_layer.dart';
import 'win_timeline.dart';
import 'won_view.dart';

/// The end of the level-complete sequence, shown when no [GameScreen.sequence]
/// is given.
const _finished = AlwaysStoppedAnimation(WinTimeline.duration);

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
    required this.onBack,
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
  final VoidCallback onBack;
  final VoidCallback onHint;
  final VoidCallback onShowCategory;
  final VoidCallback onNext;
  final VoidCallback onExtraGuess;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final top = math.max(insets.top + 8, 34.0);
    final seq = state.status == GameStatus.won ? sequence ?? _finished : null;
    final play = PlayLayer(
      state: state,
      sequence: seq,
      top: top,
      onLetter: onLetter,
      onDelete: onDelete,
      onSubmit: onSubmit,
      onShowCategory: onShowCategory,
      onExtraGuess: onExtraGuess,
      onRestart: onRestart,
    );

    return DefaultTextStyle(
      style: AppText.night(14),
      child: Stack(
        children: [
          const Positioned.fill(child: SkyImage(SkyImage.desert)),
          if (seq == null)
            play
          else ...[
            // The board gives way to the sky once the winning row has turned.
            SequenceBuilder(
              sequence: seq,
              builder: (context, t) => IgnorePointer(
                child: Opacity(opacity: WinTimeline.playOpacity(t), child: play),
              ),
            ),
            Positioned.fill(
              child: WonView(
                state: state,
                sequence: seq,
                top: top,
                onNext: onNext,
              ),
            ),
          ],
          Positioned(
            top: top - RoundIconButton.margin,
            left: 0,
            right: 0,
            child: GameTopBar(
              level: state.level,
              coinBadge: _coinBadge(seq),
              onBack: onBack,
              onHint: onHint,
            ),
          ),
        ],
      ),
    );
  }

  /// The counter, animated while coins land during the win sequence.
  Widget _coinBadge(Animation<double>? seq) {
    final reward = state.reward;
    if (seq == null || reward == null) return CoinBadge(state.coins);
    final flights = WinTimeline.flights(reward.stars);
    final before = state.coins - reward.coins;
    return SequenceBuilder(
      sequence: seq,
      builder: (context, t) => CoinBadge(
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
