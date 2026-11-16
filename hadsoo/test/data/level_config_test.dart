import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/words/level_config.dart';

LevelConfig _shipped() =>
    LevelConfig.fromJson(File('assets/config/levels.json').readAsStringSync());

void main() {
  group('shipped config', () {
    final config = _shipped();

    test('every level has a word length and rules, with no gaps', () {
      for (var level = 1; level <= config.lastLevel; level++) {
        expect(config.wordLengthFor(level), 5, reason: 'level $level');
        expect(config.rulesFor(level).maxGuesses, 6);
      }
    });

    test(
      'stars and coins follow the design: 1-3 guesses 3 stars, 4-5 two, 6 one',
      () {
        final rules = config.rulesFor(1);
        final expected = {
          1: (3, 30),
          3: (3, 30),
          4: (2, 20),
          5: (2, 20),
          6: (1, 10),
        };
        for (final e in expected.entries) {
          final reward = rules.rewardForGuess(e.key);
          expect(
            (reward.stars, reward.coins),
            e.value,
            reason: 'guess ${e.key}',
          );
        }
      },
    );

    test('the star meter shows the best result still possible', () {
      final rules = config.rulesFor(1);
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
      "startingCoins": 5, "toastMillis": 100, "restartMillis": 200,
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
      expect(config.restartDelay, const Duration(milliseconds: 200));
      expect(config.rulesFor(1).maxGuesses, 5);
    });
  });
}
