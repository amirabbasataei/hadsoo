import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _answer = 'ستاره';

/// The solved boards of the draft: three guesses for 3 stars, six for 1.
const _boards = {
  3: ['پرنده', 'ساحره', 'ستاره'],
  2: ['پرنده', 'سفارش', 'ساحره', 'ستاره'],
  1: ['پرنده', 'مهتاب', 'سفارش', 'سرباز', 'ساحره', 'ستاره'],
};

/// Stars earned on the six levels before the one just won.
const _before = [3, 2, 3, 2, 1, 3];

void main() {
  final constellations = Constellations.fromJson(
    File('assets/config/constellations.json').readAsStringSync(),
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  GameState won(int stars, {int level = 57}) {
    final guesses = _boards[stars]!;
    final star = constellations.starOf(level);
    return GameState(
      status: GameStatus.won,
      level: level,
      answer: _answer,
      maxGuesses: 6,
      guesses: guesses,
      marks: [for (final g in guesses) evaluateGuess(g, _answer)],
      coins: 350 + stars * 10,
      maxStars: stars,
      reward: LevelReward(stars: stars, coins: stars * 10),
      constellation: star.constellation,
      earned: [
        for (var i = 0; i < star.index; i++) _before[i % _before.length],
        stars,
      ],
    );
  }

  Future<void> expectGolden(WidgetTester tester, String name) => expectLater(
    find.byType(GameScreen),
    matchesGoldenFile('goldens/$name.png'),
  );

  // The final picture of the draft, with the 3 and the 1 star result.
  for (final stars in [3, 1]) {
    designTest('win with $stars stars', (tester) async {
      await pumpGameScreen(tester, won(stars));
      await expectGolden(tester, 'win_${stars}_stars');
    });
  }

  // The sequence, frame by frame: row hopping, board giving way, the new star
  // igniting, the coins flying.
  const frames = {1: 1.0, 2: 2.5, 3: 3.8, 4: 5.0};
  for (final MapEntry(key: number, value: seconds) in frames.entries) {
    designTest('win storyboard $number at $seconds s', (tester) async {
      await pumpGameScreen(tester, won(3), seconds: seconds);
      await expectGolden(tester, 'win_storyboard_$number');
    });
  }

  designTest('the last star of a constellation leaves its figure to the sky map', (
    tester,
  ) async {
    final last = constellations.all.first.toLevel;
    await pumpGameScreen(tester, won(3, level: last));
    await expectGolden(tester, 'win_constellation_complete');
  });
}
