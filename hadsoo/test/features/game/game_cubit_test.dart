import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';
import 'package:hadsoo/features/game/cubit/game_cubit.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';

const _config = '''
{
  "startingCoins": 100, "toastMillis": 50, "restartMillis": 50,
  "bands": [{"fromLevel": 1, "toLevel": 2, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 3, "tiers": [
    {"upToGuess": 1, "stars": 3, "coins": 30},
    {"upToGuess": 2, "stars": 2, "coins": 20},
    {"upToGuess": 3, "stars": 1, "coins": 10}
  ]}}
}''';

const _wrong = 'پرنده';
const _answer = 'ستاره';

void main() {
  late AppDatabase db;
  late GameCubit cubit;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cubit = GameCubit(
      const WordLists({
        5: WordList(
          answers: [_answer, 'مهتاب'],
          guesses: {_answer, 'مهتاب', _wrong, 'ساحره'},
        ),
      }),
      LevelConfig.fromJson(_config),
      db,
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  void type(String word) => word.split('').forEach(cubit.typeLetter);

  blocTest<GameCubit, GameState>(
    'starts level 1 with the starting coins',
    build: () => cubit,
    act: (c) => c.start(),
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
      await c.start();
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
      await c.start();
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
      await c.start();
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
      await c.start();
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
      await c.start();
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
      expect(await db.levelToPlay(lastLevel: 2), 2);
    },
  );

  blocTest<GameCubit, GameState>(
    'next level opens the following word and keeps the coins',
    build: () => cubit,
    act: (c) async {
      await c.start();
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
    'running out of guesses loses the level, then it restarts',
    build: () => cubit,
    act: (c) async {
      await c.start();
      for (var i = 0; i < 3; i++) {
        type(_wrong);
        await c.submit();
      }
    },
    verify: (c) {
      expect(c.state.status, GameStatus.lost);
      expect(c.state.message, GameMessage.lost);
      expect(c.state.coins, 100);
    },
    wait: const Duration(milliseconds: 20),
  );

  blocTest<GameCubit, GameState>(
    'a lost level starts again after the restart delay',
    build: () => cubit,
    act: (c) async {
      await c.start();
      for (var i = 0; i < 3; i++) {
        type(_wrong);
        await c.submit();
      }
    },
    wait: const Duration(milliseconds: 120),
    verify: (c) {
      expect(c.state.status, GameStatus.playing);
      expect(c.state.level, 1);
      expect(c.state.guesses, isEmpty);
    },
  );
}
