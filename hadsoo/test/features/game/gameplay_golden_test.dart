import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _answer = 'ستاره';
const _guesses = ['پرنده', 'مهتاب', 'ساحره'];

GameState _state({
  List<String> guesses = _guesses,
  String current = 'ستا',
  Map<int, String> hints = const {},
  GameMessage? message,
}) => GameState(
  status: GameStatus.playing,
  level: 57,
  answer: _answer,
  category: 'طبیعت',
  guesses: guesses,
  marks: [for (final g in guesses) evaluateGuess(g, _answer)],
  current: current,
  hints: hints,
  hintCost: 10,
  message: message,
  coins: 350,
  maxStars: 2,
);

/// The most crowded board: seven letters and the extra seventh row.
GameState _longest() {
  const answer = 'خانواده';
  final guesses = List.filled(6, 'دانشگاه');
  return GameState(
    status: GameStatus.playing,
    level: 312,
    answer: answer,
    category: 'مردم',
    categoryShown: true,
    maxGuesses: 7,
    guesses: guesses,
    marks: [for (final g in guesses) evaluateGuess(g, answer)],
    current: 'خان',
    extraGuessUsed: true,
    coins: 350,
    maxStars: 1,
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  final screens = {
    // The state of the approved draft, test/mockups/goldens/game_desert.png.
    'gameplay': _state(),
    'gameplay_hint_and_message': _state(
      current: 'س',
      hints: const {1: 'ت'},
      message: GameMessage.notEnoughLetters,
    ),
  };

  final narrow = {
    'gameplay_360x800': (_state(), const Size(360, 800)),
    'gameplay_360x640_seven': (_longest(), const Size(360, 640)),
  };

  final all = {
    for (final MapEntry(key: name, value: state) in screens.entries)
      name: (state, const Size(411, 914)),
    ...narrow,
  };

  for (final MapEntry(key: name, value: (state, size)) in all.entries) {
    designTest(name, (tester) async {
      await pumpGameScreen(tester, state, size: size);
      await expectLater(
        find.byType(GameScreen),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
