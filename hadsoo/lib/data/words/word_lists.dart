import 'dart:convert';

import 'package:flutter/services.dart';

import 'level_config.dart';

/// Answers (possible level words, easiest first) and the larger set of words a
/// player may enter, for one word length. All words are normalized.
class WordList {
  const WordList({required this.answers, required this.guesses});

  final List<String> answers;
  final Set<String> guesses;
}

class WordLists {
  const WordLists(this._byLength, this._categories);

  final Map<int, WordList> _byLength;

  /// The category label of every answer.
  final Map<String, String> _categories;

  static Future<WordLists> load(AssetBundle bundle, LevelConfig config) async {
    final lists = <int, WordList>{};
    for (final length in config.wordLengths) {
      final answers = await _readWords(
        bundle,
        'assets/words/answers_$length.json',
      );
      final guesses = await _readWords(
        bundle,
        'assets/words/guesses_$length.json',
      );
      lists[length] = WordList(answers: answers, guesses: guesses.toSet());
    }
    return WordLists(lists, await _readCategories(bundle));
  }

  static Future<List<String>> _readWords(
    AssetBundle bundle,
    String path,
  ) async {
    final data = jsonDecode(await bundle.loadString(path)) as List;
    return data.cast<String>();
  }

  /// The file groups the answers by category; this maps each word to its label.
  static Future<Map<String, String>> _readCategories(AssetBundle bundle) async {
    final data =
        jsonDecode(await bundle.loadString('assets/words/categories.json'))
            as List;
    return {
      for (final category in data)
        for (final word in category['words'] as List)
          word as String: category['label'] as String,
    };
  }

  /// The word for [level]; the same for every player.
  String answerFor(LevelConfig config, int level) {
    final list = _byLength[config.wordLengthFor(level)]!;
    return list.answers[config.wordIndexFor(level)];
  }

  /// The category label of an answer.
  String categoryOf(String answer) => _categories[answer]!;

  bool isValidGuess(String word) =>
      _byLength[word.length]?.guesses.contains(word) ?? false;
}
