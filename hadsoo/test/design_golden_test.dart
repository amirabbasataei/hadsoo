import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';

import 'helpers/design_comparator.dart';
import 'helpers/design_harness.dart';
import 'helpers/fonts.dart';
import 'helpers/game_screen_pump.dart';

const _answer = 'ستاره';

/// The solved boards of the three end states in the design.
const _boards = {
  3: ['پرنده', 'ساحره', 'ستاره'],
  2: ['پرنده', 'سفارش', 'ساحره', 'ستاره'],
  1: ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستاره'],
};

GameState _won(int stars) => GameState(
  status: GameStatus.won,
  level: 12,
  answer: _answer,
  maxGuesses: 6,
  guesses: _boards[stars]!,
  marks: [for (final g in _boards[stars]!) evaluateGuess(g, _answer)],
  coins: 350 + stars * 10,
  maxStars: stars,
  reward: LevelReward(stars: stars, coins: stars * 10),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    goldenFileComparator = DesignComparator(
      Uri.parse('test/design_golden_test.dart'),
    );
  });

  Future<void> expectDesign(WidgetTester tester, String name) => expectLater(
    find.byType(GameScreen),
    matchesGoldenFile('design_reference/$name.png'),
  );

  for (final stars in [3, 2, 1]) {
    designTest('level complete with $stars stars matches the design', (
      tester,
    ) async {
      await pumpGameScreen(tester, _won(stars), seconds: 6);
      await expectDesign(tester, 'complete_$stars');
    });
  }

  const storyboard = {1: .55, 2: 1.85, 3: 2.6, 4: 4.05};
  for (final frame in storyboard.entries) {
    designTest(
      'level complete storyboard ${frame.key} (${frame.value} s) matches the design',
      (tester) async {
        await pumpGameScreen(tester, _won(3), seconds: frame.value);
        await expectDesign(tester, 'storyboard_${frame.key}');
      },
    );
  }
}
