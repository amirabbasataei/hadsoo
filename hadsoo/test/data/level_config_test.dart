import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/words/level_config.dart';

LevelConfig _shipped() =>
    LevelConfig.fromJson(File('assets/config/levels.json').readAsStringSync());

void main() {
  group('shipped config', () {
    final config = _shipped();

    test('word length rises with the level and never goes back', () {
      var previous = 0;
      for (var level = 1; level <= config.lastLevel; level++) {
        final length = config.wordLengthFor(level);
        expect(length, greaterThanOrEqualTo(previous), reason: 'level $level');
        expect(config.rulesFor(level).maxGuesses, greaterThanOrEqualTo(5));
        previous = length;
      }
    });

    test('bands are 10 x 3, 40 x 4, 92 x 5, 100 x 6 and 70 x 7 letters', () {
      final counts = <int, int>{};
      for (var level = 1; level <= config.lastLevel; level++) {
        counts.update(
          config.wordLengthFor(level),
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
      expect(counts, {3: 10, 4: 40, 5: 92, 6: 100, 7: 70});
    });

    test('5-letter stars and coins: 1-3 guesses 3 stars, 4-5 two, 6 one', () {
      final rules = config.rulesFor(51);
      final expected = {
        1: (3, 30),
        3: (3, 30),
        4: (2, 20),
        5: (2, 20),
        6: (1, 10),
      };
      for (final e in expected.entries) {
        final reward = rules.rewardForGuess(e.key);
        expect((reward.stars, reward.coins), e.value, reason: 'guess ${e.key}');
      }
    });

    test('a constellation is golden from 80 % of its stars, rounded up', () {
      expect(config.goldenThreshold(10), 24);
      expect(config.goldenThreshold(12), 29);
      expect(config.isGolden([3, 3, 3, 3, 3, 3, 3, 3, 0, 0]), isTrue);
      expect(config.isGolden([3, 3, 3, 3, 3, 3, 3, 2, 0, 0]), isFalse);
      expect(config.isGolden(List.filled(12, 2)), isFalse);
      expect(config.isGolden([...List.filled(5, 3), ...List.filled(7, 2)]), isTrue);
    });

    test('finishing a constellation pays 50 coins, a golden one 100', () {
      expect(config.completionReward(List.filled(10, 1)), 50);
      expect(config.completionReward(List.filled(10, 3)), 100);
    });

    test('a bought extra guess earns the last tier', () {
      final reward = config.rulesFor(51).rewardForGuess(7);
      expect((reward.stars, reward.coins), (1, 10));
    });

    test('the star meter shows the best result still possible', () {
      final rules = config.rulesFor(51);
      expect(rules.maxStarsAfter(0), 3);
      expect(rules.maxStarsAfter(2), 3);
      expect(rules.maxStarsAfter(3), 2);
      expect(rules.maxStarsAfter(4), 2);
      expect(rules.maxStarsAfter(5), 1);
      expect(rules.maxStarsAfter(6), 0);
    });
  });

  group('progression', () {
    const json = '''
    {
      "startingCoins": 5, "hintCost": 7, "toastMillis": 100, "extraGuessCost": 9, "constellationReward": 50, "goldenReward": 100, "goldenPercent": 80,
      "bands": [
        {"fromLevel": 1, "toLevel": 3, "wordLength": 4},
        {"fromLevel": 4, "toLevel": 6, "wordLength": 5},
        {"fromLevel": 7, "toLevel": 8, "wordLength": 4}
      ],
      "wordLengths": {
        "4": {"maxGuesses": 5, "tiers": [{"upToGuess": 5, "stars": 1, "coins": 1}]},
        "5": {"maxGuesses": 6, "tiers": [{"upToGuess": 6, "stars": 1, "coins": 1}]}
      }
    }''';
    final config = LevelConfig.fromJson(json);

    test('the hint cost is read from the config', () {
      expect(config.hintCost, 7);
    });

    test('word length follows the bands', () {
      expect(
        [for (var l = 1; l <= 8; l++) config.wordLengthFor(l)],
        [4, 4, 4, 5, 5, 5, 4, 4],
      );
      expect(config.lastLevel, 8);
      expect(config.wordLengths, {4, 5});
    });

    test('a word index counts earlier levels of the same length', () {
      expect(
        [for (var l = 1; l <= 8; l++) config.wordIndexFor(l)],
        [0, 1, 2, 0, 1, 2, 3, 4],
      );
    });

    test('values come from the config', () {
      expect(config.startingCoins, 5);
      expect(config.toastDuration, const Duration(milliseconds: 100));
      expect(config.extraGuessCost, 9);
      expect(config.rulesFor(1).maxGuesses, 5);
    });
  });
}

