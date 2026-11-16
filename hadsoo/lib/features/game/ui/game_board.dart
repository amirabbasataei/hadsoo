import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sequence.dart';
import '../cubit/game_state.dart';
import 'letter_tile.dart';
import 'win_timeline.dart';

const _boardWidth = 328.0;
const _tileSize = 60.0;
const _tilePitch = 67.2;

/// The grid of guesses. Tiles are 60 wide on a 67.2 pitch, filling from the
/// right. Rows with fewer than 5 letters are centered; longer rows shrink to
/// fit the board. While [sequence] plays, the winning row flips and hops.
class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.state, this.sequence});

  final GameState state;
  final Animation<double>? sequence;

  @override
  Widget build(BuildContext context) {
    final won = state.status == GameStatus.won;
    final natural = (state.wordLength - 1) * _tilePitch + _tileSize;
    // A 5-letter row is 0.8 wider than the board by design; keep it unscaled.
    final rowWidth = state.wordLength <= 5
        ? math.min(natural, _boardWidth)
        : natural;
    final scale = math.min(1.0, _boardWidth / rowWidth);
    return Column(
      spacing: 11,
      children: [
        for (var r = 0; r < state.maxGuesses; r++)
          SizedBox(
            width: _boardWidth,
            height: _tileSize * scale,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: rowWidth,
                height: _tileSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var k = 0; k < state.wordLength; k++)
                      PositionedDirectional(
                        start: k * _tilePitch,
                        top: 0,
                        child:
                            won &&
                                sequence != null &&
                                r == state.guesses.length - 1
                            ? _FlipTile(
                                sequence: sequence!,
                                index: k,
                                letter: state.guesses[r][k],
                                kind: tileKindOf(state.marks[r][k]),
                              )
                            : _tile(r, k),
                      ),
                  ],
                ),
              ),
            ),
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
        return LetterTile(
          kind: TileKind.typed,
          letter: typed[slot],
          raised: slot == typed.length - 1,
        );
      }
      if (slot == typed.length) return const LetterTile(kind: TileKind.active);
    }
    return const LetterTile(kind: TileKind.empty);
  }
}

/// A tile of the winning row: turns over from ivory to its color, then hops.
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
          showHighlight: false,
          markOpacity: flipped ? 1 : 0,
          soft: BoxShadow.lerp(
            const BoxShadow(
              color: Color.fromRGBO(10, 5, 40, .3),
              offset: Offset(0, 8),
              blurRadius: 12,
            ),
            BoxShadow(
              color: AppColors.mint.withValues(alpha: .85),
              blurRadius: 22,
            ),
            hop,
          ),
        ),
      );
    },
  );
}
