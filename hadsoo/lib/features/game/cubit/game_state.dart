import 'package:equatable/equatable.dart';

import '../../../data/words/level_config.dart';
import '../../levels/data/constellations.dart';
import '../data/letter_state.dart';

enum GameStatus { loading, playing, won, lost }

enum GameMessage {
  notEnoughLetters,
  notInWordList,
  notEnoughCoins,
  noMoreHints,
  notEnoughCoinsForExtraGuess,
}

class GameState extends Equatable {
  const GameState({
    this.status = GameStatus.loading,
    this.level = 0,
    this.answer = '',
    this.category = '',
    this.categoryShown = false,
    this.maxGuesses = 6,
    this.guesses = const [],
    this.marks = const [],
    this.current = '',
    this.hints = const {},
    this.hintCost = 0,
    this.extraGuessCost = 0,
    this.extraGuessUsed = false,
    this.message,
    this.coins = 0,
    this.maxStars = 0,
    this.reward,
    this.constellation,
    this.earned = const [],
    this.bonus = 0,
  });

  final GameStatus status;
  final int level;
  final String answer;

  /// Label of the answer's category, a free hint hidden until the player asks.
  final String category;
  final bool categoryShown;
  final int maxGuesses;

  /// Submitted words and their per-letter feedback, oldest first.
  final List<String> guesses;
  final List<List<LetterState>> marks;

  /// Letters typed for the next guess.
  final String current;

  /// Letters revealed by hints, by tile position (0 is the first tile).
  /// They stay in place in every row until the level ends.
  final Map<int, String> hints;
  final int hintCost;
  final int extraGuessCost;

  /// Only one extra guess can be bought per attempt.
  final bool extraGuessUsed;
  final GameMessage? message;

  /// Coin balance, including [reward] once the level is won.
  final int coins;

  /// Most stars the player can still earn on this level.
  final int maxStars;

  /// Set when [status] is [GameStatus.won].
  final LevelReward? reward;

  /// The constellation this level's star belongs to, and the stars earned on
  /// its levels so far, the new one last (set once the level is won).
  final Constellation? constellation;
  final List<int> earned;

  /// Coins the win added on top of the reward, for finishing the constellation.
  final int bonus;

  /// This win lit the last star of the constellation.
  bool get completesConstellation =>
      status == GameStatus.won && earned.length == constellation!.stars.length;

  int get wordLength => answer.length;
  int get guessesLeft => maxGuesses - guesses.length;
  bool get canBuyExtraGuess => status == GameStatus.lost && !extraGuessUsed;

  /// Tile positions the player types into: all except the hinted ones.
  List<int> get freePositions => [
    for (var i = 0; i < wordLength; i++)
      if (!hints.containsKey(i)) i,
  ];

  /// The word in the current row: hinted letters in place, typed ones
  /// filling the other positions in order.
  String get currentWord {
    final letters = List.filled(wordLength, '');
    hints.forEach((i, letter) => letters[i] = letter);
    final free = freePositions;
    for (var j = 0; j < current.length; j++) {
      letters[free[j]] = current[j];
    }
    return letters.join();
  }

  /// The next position a hint can reveal: the first one that is neither
  /// hinted yet nor already guessed in the right place. Null when none is left.
  int? get hintPosition {
    for (var i = 0; i < wordLength; i++) {
      final found = marks.any((row) => row[i] == LetterState.correct);
      if (!hints.containsKey(i) && !found) return i;
    }
    return null;
  }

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
    bool? categoryShown,
    int? maxGuesses,
    bool? extraGuessUsed,
    List<String>? guesses,
    List<List<LetterState>>? marks,
    String? current,
    Map<int, String>? hints,
    GameMessage? message,
    bool clearMessage = false,
    int? coins,
    int? maxStars,
    LevelReward? reward,
    List<int>? earned,
    int? bonus,
  }) => GameState(
    status: status ?? this.status,
    level: level,
    answer: answer,
    category: category,
    categoryShown: categoryShown ?? this.categoryShown,
    maxGuesses: maxGuesses ?? this.maxGuesses,
    guesses: guesses ?? this.guesses,
    marks: marks ?? this.marks,
    current: current ?? this.current,
    hints: hints ?? this.hints,
    hintCost: hintCost,
    extraGuessCost: extraGuessCost,
    extraGuessUsed: extraGuessUsed ?? this.extraGuessUsed,
    message: clearMessage ? null : (message ?? this.message),
    coins: coins ?? this.coins,
    maxStars: maxStars ?? this.maxStars,
    reward: reward ?? this.reward,
    constellation: constellation,
    earned: earned ?? this.earned,
    bonus: bonus ?? this.bonus,
  );

  @override
  List<Object?> get props => [
    status,
    level,
    answer,
    category,
    categoryShown,
    maxGuesses,
    guesses,
    marks,
    current,
    hints,
    hintCost,
    extraGuessCost,
    extraGuessUsed,
    message,
    coins,
    maxStars,
    reward?.stars,
    reward?.coins,
    constellation?.id,
    earned,
    bonus,
  ];
}
