import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/audio/audio_service.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';
import 'package:hadsoo/features/game/cubit/game_cubit.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';

const _config = '''
{
  "startingCoins": 100, "hintCost": 40, "toastMillis": 50, "extraGuessCost": 70, "constellationReward": 50, "goldenReward": 100, "goldenPercent": 80,
  "bands": [{"fromLevel": 1, "toLevel": 2, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 3, "tiers": [
    {"upToGuess": 1, "stars": 3, "coins": 30},
    {"upToGuess": 2, "stars": 2, "coins": 20},
    {"upToGuess": 3, "stars": 1, "coins": 10}
  ]}}
}''';

const _constellations = '''
{"skies": [{"id": "s", "name": "n", "constellations": [
  {"id": "c", "fromLevel": 1, "toLevel": 2,
   "stars": [[0.2, 0.3], [0.7, 0.6]], "links": [[0, 1]]}
]}]}''';

const _wrong = 'پرنده';
const _answer = 'ستاره';

class _RecordingAudio extends AudioService {
  final played = <Sfx>[];

  @override
  void play(Sfx sfx) => played.add(sfx);
}

void main() {
  late AppDatabase db;
  late GameCubit cubit;
  late _RecordingAudio audio;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    audio = _RecordingAudio();
    cubit = GameCubit(
      const WordLists(
        {
          5: WordList(
            answers: [_answer, 'مهتاب'],
            guesses: {_answer, 'مهتاب', _wrong, 'ساحره'},
          ),
        },
        {_answer: 'آسمان', 'مهتاب': 'طبیعت'},
      ),
      LevelConfig.fromJson(_config),
      Constellations.fromJson(_constellations),
      db,
      audio,
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  void type(String word) => word.split('').forEach(cubit.typeLetter);

  Future<void> lose(GameCubit c) async {
    await c.start(1);
    for (var i = 0; i < 3; i++) {
      type(_wrong);
      await c.submit();
    }
  }

  blocTest<GameCubit, GameState>(
    'starts level 1 with the starting coins',
    build: () => cubit,
    act: (c) => c.start(1),
    verify: (c) {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.level, 1);
      expect(c.state.answer, _answer);
      expect(c.state.coins, 100);
      expect(c.state.maxStars, 3);
      expect(c.state.guessesLeft, 3);
    },
  );

  blocTest<GameCubit, GameState>(
    'typing fills the row, ignores extra and unknown letters, delete removes',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type('ستاره');
      c.typeLetter('ب');
      c.typeLetter('x');
      c.deleteLetter();
    },
    verify: (c) => expect(c.state.current, 'ستار'),
  );

  blocTest<GameCubit, GameState>(
    'submitting a short word flashes a message that then disappears',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type('ست');
      await c.submit();
    },
    wait: const Duration(milliseconds: 100),
    verify: (c) => expect(c.state.guesses, isEmpty),
    expect: () => [
      isA<GameState>(),
      isA<GameState>().having((s) => s.current, 'current', 'س'),
      isA<GameState>().having((s) => s.current, 'current', 'ست'),
      isA<GameState>().having(
        (s) => s.message,
        'message',
        GameMessage.notEnoughLetters,
      ),
      isA<GameState>().having((s) => s.message, 'message', isNull),
    ],
  );

  blocTest<GameCubit, GameState>(
    'a word outside the list does not use a guess',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type('ببببب');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.message, GameMessage.notInWordList);
      expect(c.state.guesses, isEmpty);
      expect(c.state.current, 'ببببب');
    },
  );

  blocTest<GameCubit, GameState>(
    'a wrong guess is scored, lowers the star meter and clears the row',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_wrong);
      await c.submit();
    },
    verify: (c) {
      expect(c.state.guesses, [_wrong]);
      expect(c.state.marks.single, evaluateGuess(_wrong, _answer));
      expect(c.state.current, isEmpty);
      expect(c.state.maxStars, 2);
      expect(c.state.keyStates['ه'], LetterState.correct);
      expect(c.state.keyStates['ر'], LetterState.present);
      expect(c.state.keyStates['پ'], LetterState.absent);
    },
  );

  blocTest<GameCubit, GameState>(
    'solving the word awards stars and coins and saves them',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_wrong);
      await c.submit();
      type(_answer);
      await c.submit();
    },
    verify: (c) async {
      expect(c.state.status, GameStatus.won);
      expect(c.state.reward!.stars, 2);
      expect(c.state.reward!.coins, 20);
      expect(c.state.coins, 120);
      expect(await db.coinBalance(startingCoins: 0), 120);
      expect(await db.highestFinishedLevel(), 1);
    },
  );

  blocTest<GameCubit, GameState>(
    'a win lists the stars earned so far in its constellation, the new one last',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_answer);
      await c.submit();
      expect(c.state.constellation!.id, 'c');
      expect(c.state.earned, [3]);
      c.nextLevel();
      expect(c.state.earned, isEmpty);
      type(_wrong);
      await c.submit();
      type('مهتاب');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.won);
      expect(c.state.earned, [3, 2]);
    },
  );

  blocTest<GameCubit, GameState>(
    'the last level of a constellation pays the completion bonus once and '
    'leaves the next step to the sky map',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_answer);
      await c.submit();
      expect(c.state.bonus, 0);
      expect(c.state.completesConstellation, isFalse);
      c.nextLevel();
      type(_wrong);
      await c.submit();
      type('مهتاب');
      await c.submit();
      // Level 1 gave 3 stars and level 2 two: 5 of 6, golden at 80 %.
      expect(c.state.bonus, 100);
      expect(c.state.completesConstellation, isTrue);
      expect(c.state.coins, 100 + 30 + 20 + 100);
      c.nextLevel();
    },
    verify: (c) async {
      expect(c.state.status, GameStatus.won);
      expect(c.state.level, 2);
      expect(await db.coinBalance(startingCoins: 0), 250);
    },
  );

  blocTest<GameCubit, GameState>(
    'next level opens the following word and keeps the coins',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_answer);
      await c.submit();
      c.nextLevel();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.level, 2);
      expect(c.state.answer, 'مهتاب');
      expect(c.state.coins, 130);
      expect(c.state.guesses, isEmpty);
    },
  );

  blocTest<GameCubit, GameState>(
    'a hint costs coins and reveals the first letter in its place',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      await c.useHint();
    },
    verify: (c) {
      expect(c.state.hints, {0: 'س'});
      expect(c.state.coins, 60);
      expect(c.state.freePositions, [1, 2, 3, 4]);
    },
  );

  blocTest<GameCubit, GameState>(
    'typing fills around hinted letters and the guess uses them',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      await c.useHint();
      type('تاره');
      c.typeLetter('ب');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.won);
      expect(c.state.guesses, [_answer]);
    },
  );

  blocTest<GameCubit, GameState>(
    'a hint keeps working for the next rows and skips found letters',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type(_wrong); // only ه is in the right place (position 4)
      await c.submit();
      await c.useHint();
      await c.useHint();
    },
    verify: (c) {
      expect(c.state.hints, {0: 'س', 1: 'ت'});
      expect(c.state.coins, 20);
      expect(c.state.current, isEmpty);
    },
  );

  blocTest<GameCubit, GameState>(
    'a hint trims letters that no longer fit the row',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type('ستار');
      await c.useHint();
    },
    verify: (c) => expect(c.state.current, 'ستار'),
  );

  blocTest<GameCubit, GameState>(
    'a hint is refused without enough coins and spends nothing',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      await c.useHint();
      await c.useHint();
      await c.useHint();
    },
    verify: (c) {
      expect(c.state.hints, hasLength(2));
      expect(c.state.coins, 20);
      expect(c.state.message, GameMessage.notEnoughCoins);
    },
  );

  blocTest<GameCubit, GameState>(
    'no hint is charged once every letter is revealed or found',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      type('ساحره'); // س, ه and the last letters line up; ا is not in place
      await c.submit();
      await c.useHint();
    },
    verify: (c) {
      expect(c.state.hints, {1: 'ت'});
      expect(c.state.coins, 60);
    },
  );

  blocTest<GameCubit, GameState>(
    'revealing every letter solves the level',
    build: () => cubit,
    setUp: () => db
        .into(db.playerWallet)
        .insert(PlayerWalletCompanion.insert(id: const Value(0), coins: 1000)),
    act: (c) async {
      await c.start(1);
      for (var i = 0; i < 5; i++) {
        await c.useHint();
      }
    },
    verify: (c) async {
      expect(c.state.status, GameStatus.won);
      expect(c.state.guesses, [_answer]);
      expect(c.state.reward!.stars, 3);
      expect(c.state.coins, 830); // 1000 - 5 hints of 40 + 30 win
      expect(await db.highestFinishedLevel(), 1);
    },
  );

  blocTest<GameCubit, GameState>(
    'a new level starts without hints',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      await c.useHint();
      type('تاره');
      await c.submit();
      c.nextLevel();
    },
    verify: (c) {
      expect(c.state.hints, isEmpty);
      expect(c.state.coins, 90); // 100 - 40 hint + 30 win
    },
  );

  blocTest<GameCubit, GameState>(
    'running out of guesses loses the level and it stays lost',
    build: () => cubit,
    act: lose,
    wait: const Duration(milliseconds: 120),
    verify: (c) {
      expect(c.state.status, GameStatus.lost);
      expect(c.state.guesses, hasLength(3));
      expect(c.state.message, isNull);
      expect(c.state.canBuyExtraGuess, isTrue);
      expect(c.state.coins, 100);
    },
  );

  blocTest<GameCubit, GameState>(
    'an extra guess costs coins and keeps the board',
    build: () => cubit,
    act: (c) async {
      await lose(c);
      await c.buyExtraGuess();
    },
    verify: (c) async {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.guesses, hasLength(3));
      expect(c.state.guessesLeft, 1);
      expect(c.state.maxStars, 1);
      expect(c.state.coins, 30);
      expect(await db.coinBalance(startingCoins: 0), 30);
    },
  );

  blocTest<GameCubit, GameState>(
    'solving on the extra guess wins with the lowest reward',
    build: () => cubit,
    act: (c) async {
      await lose(c);
      await c.buyExtraGuess();
      type(_answer);
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.won);
      expect(c.state.reward!.stars, 1);
      expect(c.state.coins, 40); // 100 - 70 extra guess + 10 win
    },
  );

  blocTest<GameCubit, GameState>(
    'only one extra guess can be bought per attempt',
    build: () => cubit,
    setUp: () => db
        .into(db.playerWallet)
        .insert(PlayerWalletCompanion.insert(id: const Value(0), coins: 1000)),
    act: (c) async {
      await lose(c);
      await c.buyExtraGuess();
      type(_wrong);
      await c.submit();
      await c.buyExtraGuess();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.lost);
      expect(c.state.canBuyExtraGuess, isFalse);
      expect(c.state.coins, 930);
    },
  );

  blocTest<GameCubit, GameState>(
    'two quick taps buy only one extra guess',
    build: () => cubit,
    setUp: () => db
        .into(db.playerWallet)
        .insert(PlayerWalletCompanion.insert(id: const Value(0), coins: 1000)),
    act: (c) async {
      await lose(c);
      final first = c.buyExtraGuess();
      await c.buyExtraGuess();
      c.restart(); // ignored while the purchase is running
      await first;
    },
    verify: (c) {
      expect(c.state.guessesLeft, 1);
      expect(c.state.guesses, hasLength(3));
      expect(c.state.coins, 930);
    },
  );

  blocTest<GameCubit, GameState>(
    'an extra guess is refused without enough coins and spends nothing',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      await c.useHint(); // leaves 60 of the 70 needed
      for (var i = 0; i < 3; i++) {
        type('احره'); // ساحره around the hinted س
        await c.submit();
      }
      await c.buyExtraGuess();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.lost);
      expect(c.state.message, GameMessage.notEnoughCoinsForExtraGuess);
      expect(c.state.coins, 60);
    },
  );

  blocTest<GameCubit, GameState>(
    'restarting a lost level opens the same word with a clean board',
    build: () => cubit,
    act: (c) async {
      await lose(c);
      c.restart();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.level, 1);
      expect(c.state.answer, _answer);
      expect(c.state.guesses, isEmpty);
      expect(c.state.guessesLeft, 3);
      expect(c.state.extraGuessUsed, isFalse);
    },
  );

  blocTest<GameCubit, GameState>(
    'the category starts hidden and showing it costs no coins or stars',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      expect(c.state.categoryShown, isFalse);
      c.showCategory();
      c.showCategory(); // already shown: no second state or sound
    },
    skip: 1,
    expect: () => [
      isA<GameState>()
          .having((s) => s.categoryShown, 'categoryShown', isTrue)
          .having((s) => s.category, 'category', 'آسمان')
          .having((s) => s.coins, 'coins', 100)
          .having((s) => s.maxStars, 'maxStars', 3),
    ],
    verify: (_) async {
      expect(audio.played, [Sfx.button]);
      expect(await db.coinBalance(startingCoins: 100), 100);
    },
  );

  blocTest<GameCubit, GameState>(
    'a shown category survives a restart of the level',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      c.showCategory();
      for (var i = 0; i < 3; i++) {
        type(_wrong);
        await c.submit();
      }
      c.restart();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.categoryShown, isTrue);
    },
  );

  blocTest<GameCubit, GameState>(
    'the category can be shown on a lost level',
    build: () => cubit,
    act: (c) async {
      await lose(c);
      c.showCategory();
    },
    verify: (c) {
      expect(c.state.status, GameStatus.lost);
      expect(c.state.categoryShown, isTrue);
    },
  );

  blocTest<GameCubit, GameState>(
    'the next level starts with its own category hidden',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      c.showCategory();
      type(_answer);
      await c.submit();
      c.nextLevel();
    },
    verify: (c) {
      expect(c.state.categoryShown, isFalse);
      expect(c.state.category, 'طبیعت');
    },
  );

  blocTest<GameCubit, GameState>(
    'typing, deleting and a wrong guess make their sounds',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      c.typeLetter('س');
      c.deleteLetter();
      type(_wrong);
      await c.submit();
    },
    verify: (_) => expect(audio.played, [
      Sfx.tap,
      Sfx.delete,
      ...List.filled(5, Sfx.tap),
      Sfx.reveal,
    ]),
  );

  blocTest<GameCubit, GameState>(
    'rejected input is signalled with the error sound, not a tap',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      c.deleteLetter();
      await c.submit();
    },
    verify: (_) => expect(audio.played, [Sfx.error]),
  );

  blocTest<GameCubit, GameState>(
    'losing the last guess plays the lose sound instead of the reveal',
    build: () => cubit,
    act: (c) async {
      await c.start(1);
      for (var i = 0; i < 3; i++) {
        type(_wrong);
        await c.submit();
      }
    },
    verify: (_) {
      expect(audio.played.where((s) => s == Sfx.reveal), hasLength(2));
      expect(audio.played.last, Sfx.lose);
    },
    wait: const Duration(milliseconds: 20),
  );
}
