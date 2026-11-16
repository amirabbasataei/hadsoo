import 'package:equatable/equatable.dart';

import '../../../data/words/level_config.dart';
import '../data/letter_state.dart';

enum GameStatus { loading, playing, won, lost }

enum GameMessage { notEnoughLetters, notInWordList, lost }

class GameState extends Equatable {
  const GameState({
    this.status = GameStatus.loading,
    this.level = 0,
    this.answer = '',
    this.maxGuesses = 6,
    this.guesses = const [],
    this.marks = const [],
    this.current = '',
    this.message,
    this.coins = 0,
    this.maxStars = 0,
    this.reward,
  });

  final GameStatus status;
  final int level;
  final String answer;
  final int maxGuesses;

  /// Submitted words and their per-letter feedback, oldest first.
  final List<String> guesses;
  final List<List<LetterState>> marks;

  /// Letters typed for the next guess.
  final String current;
  final GameMessage? message;

  /// Coin balance, including [reward] once the level is won.
  final int coins;

  /// Most stars the player can still earn on this level.
  final int maxStars;

  /// Set when [status] is [GameStatus.won].
  final LevelReward? reward;

  int get wordLength => answer.length;
  int get guessesLeft => maxGuesses - guesses.length;

  /// Best known feedback per letter, for coloring the keyboard.
  Map<String, LetterState> get keyStates {
    final result = <String, LetterState>{};
    for (var g = 0; g < guesses.length; g++) {
      for (var i = 0; i < guesses[g].length; i++) {
        final letter = guesses[g][i];
        final mark = marks[g][i];
        final known = result[letter];
        // correct (index 0) beats present (1) beats absent (2).
        if (known == null || mark.index < known.index) result[letter] = mark;
      }
    }
    return result;
  }

  GameState copyWith({
    GameStatus? status,
    List<String>? guesses,
    List<List<LetterState>>? marks,
    String? current,
    GameMessage? message,
    bool clearMessage = false,
    int? coins,
    int? maxStars,
    LevelReward? reward,
  }) => GameState(
    status: status ?? this.status,
    level: level,
    answer: answer,
    maxGuesses: maxGuesses,
    guesses: guesses ?? this.guesses,
    marks: marks ?? this.marks,
    current: current ?? this.current,
    message: clearMessage ? null : (message ?? this.message),
    coins: coins ?? this.coins,
    maxStars: maxStars ?? this.maxStars,
    reward: reward ?? this.reward,
  );

  @override
  List<Object?> get props => [
    status,
    level,
    answer,
    maxGuesses,
    guesses,
    marks,
    current,
    message,
    coins,
    maxStars,
    reward?.stars,
    reward?.coins,
  ];
}
