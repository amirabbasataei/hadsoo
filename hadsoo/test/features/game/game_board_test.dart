import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/ui/game_board.dart';
import 'package:hadsoo/features/game/ui/letter_tile.dart';

import '../../helpers/fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  for (final answer in ['دست', 'بازی', 'پرنده', 'اشتباه', 'خانواده']) {
    testWidgets('a ${answer.length}-letter row is centered and fits', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: GameBoard(
              state: GameState(
                status: GameStatus.playing,
                answer: answer,
                current: answer,
              ),
            ),
          ),
        ),
      );

      final board = tester.getRect(find.byType(GameBoard));
      final tiles = [
        for (final e in find.byType(LetterTile).evaluate())
          if ((e.widget as LetterTile).kind == TileKind.typed)
            tester.getRect(find.byElementPredicate((x) => x == e)),
      ];
      expect(tiles, hasLength(answer.length));
      final left = tiles.map((r) => r.left).reduce((a, b) => a < b ? a : b);
      final right = tiles.map((r) => r.right).reduce((a, b) => a > b ? a : b);
      expect(left, greaterThanOrEqualTo(board.left - 1));
      expect(right, lessThanOrEqualTo(board.right + 1));
      if (answer.length < 5) {
        expect(left - board.left, closeTo(board.right - right, 1));
      }
    });
  }

  testWidgets('a hinted letter stays in place and typing skips it', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: GameBoard(
            state: const GameState(
              status: GameStatus.playing,
              answer: 'ستاره',
              hints: {1: 'ت'},
              current: 'س',
            ),
          ),
        ),
      ),
    );

    final tiles = find
        .byType(LetterTile)
        .evaluate()
        .map((e) => e.widget as LetterTile);
    final firstRow = tiles.take(5).toList();
    expect(firstRow.map((t) => t.kind), [
      TileKind.typed,
      TileKind.hint,
      TileKind.active,
      TileKind.empty,
      TileKind.empty,
    ]);
    expect(firstRow[1].letter, 'ت');
  });
}
