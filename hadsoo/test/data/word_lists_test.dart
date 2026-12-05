import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/utils/text_normalizer.dart';
import 'package:hadsoo/data/words/level_config.dart';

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
