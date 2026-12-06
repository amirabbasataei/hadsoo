import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../../data/database/app_database.dart';
import '../../../data/words/level_config.dart';
import '../../../data/words/word_lists.dart';
import '../../levels/data/constellations.dart';
import '../data/letter_state.dart';
import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit(
    this._words,
    this._config,
    this._constellations,
    this._db,
    this._audio,
  ) : super(const GameState());

  final WordLists _words;
  final LevelConfig _config;
  final Constellations _constellations;
  final AppDatabase _db;
  final AudioService _audio;
  Timer? _messageTimer;

  /// A purchase is in progress; no second one or restart may overlap it.
  bool _buying = false;

  /// Opens [level]. The sky map only offers the first level not finished yet.
  Future<void> start(int level) async {
    final coins = await _db.coinBalance(startingCoins: _config.startingCoins);
    if (!isClosed) _begin(level.clamp(1, _config.lastLevel), coins);
  }

  void _begin(int level, int coins, {bool categoryShown = false}) {
    final rules = _config.rulesFor(level);
    final answer = _words.answerFor(_config, level);
    emit(
      GameState(
        status: GameStatus.playing,
        level: level,
        answer: answer,
        category: _words.categoryOf(answer),
        categoryShown: categoryShown,
        constellation: _constellations.starOf(level).constellation,
        maxGuesses: rules.maxGuesses,
        hintCost: _config.hintCost,
        extraGuessCost: _config.extraGuessCost,
        coins: coins,
        maxStars: rules.maxStarsAfter(0),
      ),
    );
  }

  void typeLetter(String letter) {
    if (state.status != GameStatus.playing) return;
    if (!keyboardLetters.contains(letter) ||
        state.current.length >= state.freePositions.length) {
      return;
    }
    _audio.play(Sfx.tap);
    emit(state.copyWith(current: state.current + letter, clearMessage: true));
  }

  void deleteLetter() {
    if (state.status != GameStatus.playing || state.current.isEmpty) return;
    _audio.play(Sfx.delete);
    emit(
      state.copyWith(
        current: state.current.substring(0, state.current.length - 1),
      ),
    );
  }

  Future<void> submit() async {
    if (state.status != GameStatus.playing) return;
    if (state.current.length < state.freePositions.length) {
      return _flash(GameMessage.notEnoughLetters);
    }
    final guess = state.currentWord;
    if (!_words.isValidGuess(guess)) return _flash(GameMessage.notInWordList);

    final guesses = [...state.guesses, guess];
    final marks = [...state.marks, evaluateGuess(guess, state.answer)];
    final rules = _config.rulesFor(state.level);

    if (guess == state.answer) {
      final reward = rules.rewardForGuess(guesses.length);
      final constellation = state.constellation!;
      final win = await _db.recordWin(
        level: state.level,
        stars: reward.stars,
        coins: reward.coins,
        startingCoins: _config.startingCoins,
        fromLevel: constellation.fromLevel,
        toLevel: constellation.toLevel,
        bonusFor: _config.completionReward,
      );
      if (isClosed) return;
      _messageTimer?.cancel();
      _audio.play(Sfx.reveal);
      emit(
        state.copyWith(
          status: GameStatus.won,
          guesses: guesses,
          marks: marks,
          current: '',
          clearMessage: true,
          coins: win.balance,
          maxStars: reward.stars,
          reward: reward,
          earned: win.earned,
          bonus: win.bonus,
        ),
      );
    } else if (guesses.length >= state.maxGuesses) {
      _messageTimer?.cancel();
      _audio.play(Sfx.lose);
      emit(
        state.copyWith(
          status: GameStatus.lost,
          guesses: guesses,
          marks: marks,
          current: '',
          clearMessage: true,
          maxStars: 0,
        ),
      );
    } else {
      _audio.play(Sfx.reveal);
      emit(
        state.copyWith(
          guesses: guesses,
          marks: marks,
          current: '',
          maxStars: rules.maxStarsAfter(guesses.length),
        ),
      );
    }
  }

  /// Shows the word's category. It is free and stays shown for this level.
  void showCategory() {
    if (state.status == GameStatus.loading || state.categoryShown) return;
    _audio.play(Sfx.button);
    emit(state.copyWith(categoryShown: true));
  }

  /// Pays for a hint: reveals one more letter in its place for the rest of
  /// the level. Does nothing (and costs nothing) if there is nothing to
  /// reveal or the player cannot afford it. Revealing the last letter solves
  /// the level.
  Future<void> useHint() async {
    if (state.status != GameStatus.playing || _buying) return;
    final position = state.hintPosition;
    if (position == null) return _flash(GameMessage.noMoreHints);
    _buying = true;
    try {
      final balance = await _db.spendCoins(
        cost: _config.hintCost,
        startingCoins: _config.startingCoins,
      );
      if (isClosed) return;
      if (balance == null) return _flash(GameMessage.notEnoughCoins);
      _audio.play(Sfx.hint);
      final hints = {...state.hints, position: state.answer[position]};
      final slots = state.wordLength - hints.length;
      emit(
        state.copyWith(
          hints: hints,
          coins: balance,
          current: state.current.length > slots
              ? state.current.substring(0, slots)
              : state.current,
          clearMessage: true,
        ),
      );
      // Every letter revealed: the word is complete, so finish the level.
      if (slots == 0) await submit();
    } finally {
      _buying = false;
    }
  }

  /// Pays for one more guess on a lost level, keeping the board and hints.
  Future<void> buyExtraGuess() async {
    if (!state.canBuyExtraGuess || _buying) return;
    _buying = true;
    try {
      final balance = await _db.spendCoins(
        cost: _config.extraGuessCost,
        startingCoins: _config.startingCoins,
      );
      if (isClosed) return;
      if (balance == null) {
        return _flash(GameMessage.notEnoughCoinsForExtraGuess);
      }
      _audio.play(Sfx.hint);
      emit(
        state.copyWith(
          status: GameStatus.playing,
          maxGuesses: state.maxGuesses + 1,
          extraGuessUsed: true,
          coins: balance,
          maxStars: _config
              .rulesFor(state.level)
              .rewardForGuess(state.guesses.length + 1)
              .stars,
          clearMessage: true,
        ),
      );
    } finally {
      _buying = false;
    }
  }

  /// Starts a lost level over, with the same word.
  void restart() {
    if (state.status != GameStatus.lost || _buying) return;
    _audio.play(Sfx.button);
    _messageTimer?.cancel();
    _begin(state.level, state.coins, categoryShown: state.categoryShown);
  }

  /// Moves on after a win to the next level of the constellation. The last
  /// level of one is left for the sky map instead.
  void nextLevel() {
    if (state.status != GameStatus.won || state.completesConstellation) return;
    _audio.play(Sfx.button);
    _begin(state.level + 1, state.coins);
  }

  void _flash(GameMessage message) {
    _audio.play(Sfx.error);
    emit(state.copyWith(message: message));
    _messageTimer?.cancel();
    _messageTimer = Timer(_config.toastDuration, () {
      if (!isClosed) emit(state.copyWith(clearMessage: true));
    });
  }

  @override
  Future<void> close() {
    _messageTimer?.cancel();
    return super.close();
  }
}
