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
  const WordLists(this._byLength);

  final Map<int, WordList> _byLength;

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
    return WordLists(lists);
  }

  static Future<List<String>> _readWords(
    AssetBundle bundle,
    String path,
  ) async {
    final data = jsonDecode(await bundle.loadString(path)) as List;
    return data.cast<String>();
  }

  /// The word for [level]; the same for every player.
  String answerFor(LevelConfig config, int level) {
    final list = _byLength[config.wordLengthFor(level)]!;
    return list.answers[config.wordIndexFor(level)];
  }

  bool isValidGuess(String word) =>
      _byLength[word.length]?.guesses.contains(word) ?? false;
}
