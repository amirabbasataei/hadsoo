import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';

import 'helpers/design_comparator.dart';
import 'helpers/fonts.dart';

const _answer = 'ستاره';

GameState _state({
  required List<String> guesses,
  String current = '',
  GameStatus status = GameStatus.playing,
  GameMessage? message,
  int coins = 350,
  int maxStars = 0,
  LevelReward? reward,
}) => GameState(
  status: status,
  level: 12,
  answer: _answer,
  maxGuesses: 6,
  guesses: guesses,
  marks: [for (final g in guesses) evaluateGuess(g, _answer)],
  current: current,
  message: message,
  coins: coins,
  maxStars: maxStars,
  reward: reward,
);

/// The solved boards of the three end states in the design.
const _boards = {
  3: ['پرنده', 'ساحره', 'ستاره'],
  2: ['پرنده', 'سفارش', 'ساحره', 'ستاره'],
  1: ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستاره'],
};

GameState _won(int stars) => _state(
  guesses: _boards[stars]!,
  status: GameStatus.won,
  coins: 350 + stars * 10,
  maxStars: stars,
  reward: LevelReward(stars: stars, coins: stars * 10),
);

/// flutter_test turns shadow blur off, but the design has blurred shadows. The
/// flag must be back to its default before the test body ends.
void designTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  });
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    goldenFileComparator = DesignComparator(
      Uri.parse('test/design_golden_test.dart'),
    );
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    GameState state, {
    double? seconds,
  }) async {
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
            sequence: seconds == null ? null : AlwaysStoppedAnimation(seconds),
            onLetter: (_) {},
            onDelete: () {},
            onSubmit: () {},
            onHint: () {},
            onNext: () {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> expectDesign(WidgetTester tester, String name) => expectLater(
    find.byType(GameScreen),
    matchesGoldenFile('design_reference/$name.png'),
  );

  designTest('gameplay matches the design', (tester) async {
    await pumpScreen(
      tester,
      _state(
        guesses: ['پرنده', 'مهتاب', 'ساحره'],
        current: 'ستا',
        message: GameMessage.notEnoughLetters,
        maxStars: 2,
      ),
    );
    await expectDesign(tester, 'gameplay');
  });

  for (final stars in [3, 2, 1]) {
    designTest('level complete with $stars stars matches the design', (
      tester,
    ) async {
      await pumpScreen(tester, _won(stars), seconds: 6);
      await expectDesign(tester, 'complete_$stars');
    });
  }

  const storyboard = {1: .55, 2: 1.85, 3: 2.6, 4: 4.05};
  for (final frame in storyboard.entries) {
    designTest(
      'level complete storyboard ${frame.key} (${frame.value} s) matches the design',
      (tester) async {
        await pumpScreen(tester, _won(3), seconds: frame.value);
        await expectDesign(tester, 'storyboard_${frame.key}');
      },
    );
  }
}
