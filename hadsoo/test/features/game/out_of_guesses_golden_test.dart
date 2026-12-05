import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';

const _answer = 'ستاره';
const _sixMisses = ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستایش'];

GameState _state({
  GameStatus status = GameStatus.lost,
  int maxGuesses = 6,
  List<String> guesses = _sixMisses,
  String current = '',
  bool extraGuessUsed = false,
  GameMessage? message,
  int coins = 350,
  int maxStars = 0,
}) => GameState(
  status: status,
  level: 12,
  answer: _answer,
  maxGuesses: maxGuesses,
  guesses: guesses,
  marks: [for (final g in guesses) evaluateGuess(g, _answer)],
  current: current,
  hintCost: 10,
  extraGuessCost: 20,
  extraGuessUsed: extraGuessUsed,
  message: message,
  coins: coins,
  maxStars: maxStars,
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  final screens = {
    'out_of_guesses': _state(),
    'out_of_guesses_no_coins': _state(
      coins: 5,
      message: GameMessage.notEnoughCoinsForExtraGuess,
    ),
    'extra_guess_row': _state(
      status: GameStatus.playing,
      maxGuesses: 7,
      extraGuessUsed: true,
      current: 'ستا',
      coins: 330,
      maxStars: 1,
    ),
    'out_of_guesses_after_extra': _state(
      maxGuesses: 7,
      guesses: [..._sixMisses, 'پرنده'],
      extraGuessUsed: true,
      coins: 330,
    ),
  };

  for (final MapEntry(key: name, value: state) in screens.entries) {
    designTest(name, (tester) async {
      tester.view
        ..physicalSize = const Size(411, 914)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(411, 914)),
            child: GameScreen(
              state: state,
              onLetter: (_) {},
              onDelete: () {},
              onSubmit: () {},
              onHint: () {},
              onNext: () {},
              onExtraGuess: () {},
              onRestart: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(GameScreen),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
