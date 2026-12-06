import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';
import 'package:hadsoo/features/game/ui/out_of_guesses_panel.dart';

import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _answer = 'ستاره';
const _misses = ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستایش'];

GameState _state({
  GameStatus status = GameStatus.lost,
  int coins = 350,
  bool extraGuessUsed = false,
}) => GameState(
  status: status,
  level: 12,
  answer: _answer,
  maxGuesses: 6,
  guesses: _misses,
  marks: [for (final g in _misses) evaluateGuess(g, _answer)],
  extraGuessCost: 20,
  extraGuessUsed: extraGuessUsed,
  coins: coins,
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  for (final size in [const Size(360, 640), const Size(411, 914)]) {
    testWidgets('the panel is as tall as the keyboard at ${size.width.toInt()}', (
      tester,
    ) async {
      await pumpGameScreen(tester, _state(status: GameStatus.playing), size: size);
      final keyboard = tester.getRect(find.byType(GameKeyboard));
      await pumpGameScreen(tester, _state(), size: size);
      expect(tester.getRect(find.byType(OutOfGuessesPanel)), keyboard);
    });
  }

  testWidgets('the player can buy an extra guess or start over', (
    tester,
  ) async {
    var bought = 0, restarted = 0;
    await pumpGameScreen(
      tester,
      _state(),
      onExtraGuess: () => bought++,
      onRestart: () => restarted++,
    );
    await tester.tap(find.text(Strings.extraGuess));
    await tester.tap(find.text(Strings.restart));
    expect((bought, restarted), (1, 1));
    expect(find.text(Strings.answerStillHidden), findsOneWidget);
    expect(find.text(_answer), findsNothing);
  });

  testWidgets('a player who cannot afford it can still tap, to be told the '
      'price', (tester) async {
    var bought = 0;
    await pumpGameScreen(
      tester,
      _state(coins: 5),
      onExtraGuess: () => bought++,
    );
    await tester.tap(find.text(Strings.extraGuess));
    expect(bought, 1);
  });

  testWidgets('after the extra guess only starting over is left', (
    tester,
  ) async {
    await pumpGameScreen(tester, _state(extraGuessUsed: true));
    expect(find.text(Strings.extraGuess), findsNothing);
    expect(find.text(Strings.restart), findsOneWidget);
  });
}
