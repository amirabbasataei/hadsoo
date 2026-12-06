import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/sequence.dart';
import '../cubit/game_state.dart';
import 'letter_tile.dart';
import 'stone_face.dart';
import 'win_timeline.dart';

const _gap = 8.0;

/// The grid of guesses, filling from the right. It takes its natural size; the
/// screen scales it down where it does not fit. While [sequence] plays, the
/// winning row flips and hops.
class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.state, this.sequence});

  final GameState state;
  final Animation<double>? sequence;

  @override
  Widget build(BuildContext context) {
    final won = state.status == GameStatus.won;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        for (var r = 0; r < state.maxGuesses; r++)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [
              for (var k = 0; k < state.wordLength; k++)
                won && sequence != null && r == state.guesses.length - 1
                    ? _FlipTile(
                        sequence: sequence!,
                        index: k,
                        letter: state.guesses[r][k],
                        kind: tileKindOf(state.marks[r][k]),
                      )
                    : _tile(r, k),
            ],
          ),
      ],
    );
  }

  Widget _tile(int row, int col) {
    if (row < state.guesses.length) {
      return LetterTile(
        kind: tileKindOf(state.marks[row][col]),
        letter: state.guesses[row][col],
      );
    }
    if (row == state.guesses.length && state.status == GameStatus.playing) {
      final hinted = state.hints[col];
      if (hinted != null) {
        return LetterTile(kind: TileKind.hint, letter: hinted);
      }
      final typed = state.current;
      final slot = state.freePositions.indexOf(col);
      if (slot < typed.length) {
        return LetterTile(kind: TileKind.typed, letter: typed[slot]);
      }
      if (slot == typed.length) return const LetterTile(kind: TileKind.active);
    }
    return const LetterTile(kind: TileKind.empty);
  }
}

/// A tile of the winning row: turns over from typed glass to its color, then
/// hops and glows.
class _FlipTile extends StatelessWidget {
  const _FlipTile({
    required this.sequence,
    required this.index,
    required this.letter,
    required this.kind,
  });

  final Animation<double> sequence;
  final int index;
  final String letter;
  final TileKind kind;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: sequence,
    builder: (context, t) {
      final s = t - index * WinTimeline.tileStagger;
      final flipped = s >= WinTimeline.flipMid;
      final hop = WinTimeline.hop(t, index);
      final angle = WinTimeline.flipDegrees(t, index) * math.pi / 180;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, -1 / 320)
          ..rotateX(angle)
          ..translateByDouble(0, -16 * hop, 0, 1),
        child: LetterTile(
          kind: flipped ? kind : TileKind.typed,
          letter: letter,
          markOpacity: flipped ? 1 : 0,
          shadow: BoxShadow.lerp(
            StoneFace.dropShadow,
            BoxShadow(
              color: NightColors.turquoise.withValues(alpha: .85),
              blurRadius: 22,
            ),
            hop,
          ),
        ),
      );
    },
  );
}
