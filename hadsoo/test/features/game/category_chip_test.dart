import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/category_chip.dart';
import 'package:hadsoo/features/game/ui/game_board.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';
import 'package:hadsoo/features/game/ui/out_of_guesses_panel.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _answer = 'ستاره';
const _misses = ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستایش', 'پرنده'];

GameState _state({
  GameStatus status = GameStatus.playing,
  int maxGuesses = 6,
  int guessCount = 2,
  bool categoryShown = false,
}) {
  final guesses = _misses.sublist(0, guessCount);
  return GameState(
    status: status,
    level: 55,
    answer: _answer,
    category: 'اندیشه و دانش',
    categoryShown: categoryShown,
    maxGuesses: maxGuesses,
    guesses: guesses,
    marks: [for (final g in guesses) evaluateGuess(g, _answer)],
    extraGuessUsed: maxGuesses > 6,
    extraGuessCost: 20,
    hintCost: 10,
    coins: 350,
    maxStars: status == GameStatus.lost ? 0 : 2,
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  final screens = {
    'category_closed': _state(),
    'category_open': _state(categoryShown: true),
    'category_seven_rows': _state(
      maxGuesses: 7,
      guessCount: 6,
      categoryShown: true,
    ),
  };

  for (final MapEntry(key: name, value: state) in screens.entries) {
    designTest(name, (tester) async {
      await pumpGameScreen(tester, state);
      await expectLater(
        find.byType(GameScreen),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }

  // As wide as the design: the keyboard does not fit narrower phones yet.
  const shortScreen = Size(411, 640);

  final crowded = {
    'seven rows over the keyboard': (
      _state(maxGuesses: 7, guessCount: 6),
      GameKeyboard,
    ),
    'the out-of-guesses panel': (
      _state(status: GameStatus.lost, guessCount: 6),
      OutOfGuessesPanel,
    ),
    'seven rows over the out-of-guesses panel': (
      _state(status: GameStatus.lost, maxGuesses: 7, guessCount: 7),
      OutOfGuessesPanel,
    ),
  };

  for (final MapEntry(key: name, value: (state, bottom)) in crowded.entries) {
    testWidgets('on a short screen the chip fits between $name', (
      tester,
    ) async {
      await pumpGameScreen(tester, state, size: shortScreen);

      expect(find.text(Strings.showCategory).hitTestable(), findsOneWidget);
      final board = tester.getRect(find.byType(GameBoard));
      final chip = tester.getRect(find.byType(CategoryChip));
      expect(chip.top, greaterThanOrEqualTo(board.bottom));
      expect(
        chip.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(bottom)).top),
      );
    });
  }
}
