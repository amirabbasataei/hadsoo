import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/coin_badge.dart';
import 'package:hadsoo/core/widgets/round_icon.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/category_chip.dart';
import 'package:hadsoo/features/game/ui/game_board.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';
import 'package:hadsoo/features/game/ui/letter_tile.dart';
import 'package:hadsoo/features/game/ui/status_row.dart';
import 'package:hadsoo/features/game/ui/stone_face.dart';

import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _sizes = [Size(360, 640), Size(360, 800), Size(411, 914)];

/// An answer and a miss of the shortest and the longest word length.
const _words = {'دست': 'کوه', 'خانواده': 'دانشگاه'};

GameState _state(String answer, String miss, int rows) {
  final guesses = List.filled(rows - 1, miss);
  return GameState(
    status: GameStatus.playing,
    level: 312,
    answer: answer,
    category: 'اندیشه و دانش',
    categoryShown: true,
    maxGuesses: rows,
    guesses: guesses,
    marks: [for (final g in guesses) evaluateGuess(g, answer)],
    current: answer,
    coins: 99999,
    maxStars: 1,
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  for (final size in _sizes) {
    for (final MapEntry(key: answer, value: miss) in _words.entries) {
      for (final rows in [6, 7]) {
        testWidgets('a ${answer.length}-letter word with $rows rows fits '
            '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
          // Overflows fail the test by themselves.
          await pumpGameScreen(tester, _state(answer, miss, rows), size: size);
          final screen = Offset.zero & size;
          void expectOnScreen(Rect r) {
            expect(r.left, greaterThanOrEqualTo(screen.left));
            expect(r.right, lessThanOrEqualTo(screen.right));
            expect(r.top, greaterThanOrEqualTo(screen.top));
            expect(r.bottom, lessThanOrEqualTo(screen.bottom));
          }

          final keyboard = find.byType(GameKeyboard);
          final keys = find.descendant(
            of: keyboard,
            matching: find.byType(StoneFace),
          );
          final letters = Strings.keyboardRows.join().length;
          expect(keys, findsNWidgets(letters + 2));
          for (var i = 0; i < letters + 2; i++) {
            final key = tester.getRect(keys.at(i));
            expectOnScreen(key);
            expect(key.height, greaterThanOrEqualTo(48));
            expect(key.width, greaterThanOrEqualTo(25));
          }

          final tiles = find.byType(LetterTile);
          expect(tiles, findsNWidgets(answer.length * rows));
          for (var i = 0; i < answer.length * rows; i++) {
            final tile = tester.getRect(tiles.at(i));
            expectOnScreen(tile);
            expect(tile.width, closeTo(tile.height, .01));
            expect(tile.width, greaterThanOrEqualTo(30));
          }

          final board = tester.getRect(find.byType(GameBoard));
          final status = tester.getRect(find.byType(StatusRow));
          final chip = tester.getRect(find.byType(CategoryChip));
          final firstTile = tester.getRect(tiles.first);
          expect(firstTile.top, greaterThanOrEqualTo(status.bottom));
          expect(board.center.dx, closeTo(size.width / 2, .5));
          expect(
            chip.top,
            greaterThanOrEqualTo(tester.getRect(tiles.last).bottom),
          );
          expect(chip.bottom, lessThanOrEqualTo(tester.getRect(keyboard).top));

          final back = tester.getRect(find.byType(RoundIconButton).first);
          final hint = tester.getRect(find.byType(RoundIconButton).last);
          final coins = tester.getRect(find.byType(CoinBadge));
          final title = tester.getRect(find.text(Strings.level(312)));
          for (final r in [back, hint, coins, title]) {
            expectOnScreen(r);
          }
          expect(title.right, lessThanOrEqualTo(back.left));
          expect(title.left, greaterThanOrEqualTo(hint.right));
          expect(hint.left, greaterThanOrEqualTo(coins.right));
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(Strings.level(312)))
                .didExceedMaxLines,
            isFalse,
          );
        });
      }
    }
  }
}
