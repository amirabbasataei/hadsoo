import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/utils/text_normalizer.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';

List<String> _read(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as List).cast<String>();

void main() {
  final config = LevelConfig.fromJson(
    File('assets/config/levels.json').readAsStringSync(),
  );

  test('the words the splash shows are not level answers', () {
    final answers = _read(
      'assets/words/answers_${Strings.splashWord.length}.json',
    );
    expect(answers, isNot(contains(Strings.splashWord)));
    expect(answers, isNot(contains(Strings.appName)));
  });

  group('answer categories', () {
    final categories =
        (jsonDecode(File('assets/words/categories.json').readAsStringSync())
                as List)
            .cast<Map<String, dynamic>>();
    List<String> wordsOf(Map<String, dynamic> category) =>
        (category['words'] as List).cast<String>();

    test('have distinct ids and labels', () {
      for (final key in ['id', 'label']) {
        final values = categories.map((c) => c[key] as String).toList();
        expect(values.toSet().length, values.length, reason: key);
      }
    });

    test('give every answer exactly one category', () {
      final answers = [
        for (final length in config.wordLengths)
          ..._read('assets/words/answers_$length.json'),
      ];
      final categorized = categories.expand(wordsOf).toList();
      expect(categorized, unorderedEquals(answers));
    });

    test('have labels that do not contain any of their words', () {
      for (final category in categories) {
        final label = normalizeWord(category['label'] as String);
        expect(wordsOf(category).where(label.contains), isEmpty, reason: label);
      }
    });

    testWidgets('are bundled and loaded for every level', (tester) async {
      final words = (await tester.runAsync(
        () => WordLists.load(rootBundle, config),
      ))!;
      for (var level = 1; level <= config.lastLevel; level++) {
        expect(words.categoryOf(words.answerFor(config, level)), isNotEmpty);
      }
    });
  });

  for (final length in config.wordLengths) {
    group('$length-letter word lists', () {
      final answers = _read('assets/words/answers_$length.json');
      final guesses = _read('assets/words/guesses_$length.json');

      test('words are normalized, typeable and the right length', () {
        for (final word in [...answers, ...guesses]) {
          expect(normalizeWord(word), word, reason: word);
          expect(isKeyboardWord(word), isTrue, reason: word);
          expect(word.length, length, reason: word);
        }
      });

      test('have no duplicates', () {
        expect(answers.toSet().length, answers.length);
        expect(guesses.toSet().length, guesses.length);
      });

      test('every answer is also a valid guess', () {
        expect(answers.where((w) => !guesses.contains(w)), isEmpty);
      });

      test('guesses are exactly the dictionary words of this length', () {
        final dictionary = {
          for (final line in File('assets/words/fa.txt').readAsLinesSync())
            normalizeWord(line.trim()),
        }.where((w) => w.length == length && isKeyboardWord(w));
        expect(guesses.toSet(), dictionary.toSet());
      });

      test('there is a distinct answer for every level of this length', () {
        var needed = 0;
        for (final band in config.bands.where((b) => b.wordLength == length)) {
          needed += band.toLevel - band.fromLevel + 1;
        }
        expect(answers.length, greaterThanOrEqualTo(needed));
      });
    });
  }
}
