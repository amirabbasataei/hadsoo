import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';
import 'package:hadsoo/features/levels/cubit/sky_map_cubit.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';

const _config = '''
{
  "startingCoins": 100, "hintCost": 40, "toastMillis": 50, "extraGuessCost": 70, "constellationReward": 50, "goldenReward": 100, "goldenPercent": 80,
  "bands": [{"fromLevel": 1, "toLevel": 5, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 6, "tiers": [
    {"upToGuess": 6, "stars": 1, "coins": 10}
  ]}}
}''';

/// Two skies: the first has two constellations (levels 1-2 and 3-4), the
/// second one (level 5).
const _constellations = '''
{"skies": [
  {"id": "a", "name": "A", "constellations": [
    {"id": "c1", "fromLevel": 1, "toLevel": 2,
     "stars": [[0.2, 0.3], [0.7, 0.6]], "links": [[0, 1]]},
    {"id": "c2", "fromLevel": 3, "toLevel": 4,
     "stars": [[0.2, 0.3], [0.7, 0.6]], "links": [[0, 1]]}
  ]},
  {"id": "b", "name": "B", "constellations": [
    {"id": "c3", "fromLevel": 5, "toLevel": 5,
     "stars": [[0.5, 0.5]], "links": []}
  ]}
]}''';

const _words = WordLists(
  {
    5: WordList(
      answers: ['ستاره', 'مهتاب', 'آسمان', 'کهکشان', 'سپیده'],
      guesses: {},
    ),
  },
  {},
);

void main() {
  late AppDatabase db;
  late SkyMapCubit cubit;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cubit = SkyMapCubit(
      LevelConfig.fromJson(_config),
      Constellations.fromJson(_constellations),
      _words,
      db,
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  Future<void> solve(Map<int, int> stars) async {
    for (final MapEntry(key: level, value: n) in stars.entries) {
      await db.recordWin(level: level, stars: n, coins: 0, startingCoins: 100);
    }
  }

  test('a fresh install starts the first star of the first constellation', () async {
    await cubit.load();
    final s = cubit.state;
    expect(s.loaded, isTrue);
    expect(s.level, 1);
    expect(s.finished, isFalse);
    expect(s.coins, 100);
    expect(s.sky!.id, 'a');
    expect(s.current!.id, 'c1');
    expect(s.numberInSky, 1);
    expect(s.skySize, 2);
    expect(s.earned, isEmpty);
    expect(s.previous, isNull);
    expect(s.next!.id, 'c2');
  });

  test('mid-constellation, the next level is the first one not solved', () async {
    await solve({1: 3, 2: 2, 3: 1});
    await cubit.load();
    final s = cubit.state;
    expect(s.level, 4);
    expect(s.current!.id, 'c2');
    expect(s.earned, [1]);
    expect(s.totalStars, 1);
    expect(s.possibleStars, 6);
    expect(s.previous!.id, 'c1');
    expect(s.previousEarned, [3, 2]);
    expect(s.next!.id, 'c3');
  });

  test('the map moves on to the next sky', () async {
    await solve({1: 3, 2: 3, 3: 3, 4: 3});
    await cubit.load();
    final s = cubit.state;
    expect(s.level, 5);
    expect(s.sky!.id, 'b');
    expect(s.current!.id, 'c3');
    expect(s.earned, isEmpty);
    expect(s.previous!.id, 'c2');
    expect(s.next, isNull);
  });

  test('with every level solved the last constellation is shown finished', () async {
    await solve({1: 3, 2: 3, 3: 3, 4: 3, 5: 2});
    await cubit.load();
    final s = cubit.state;
    expect(s.finished, isTrue);
    expect(s.level, 5);
    expect(s.current!.id, 'c3');
    expect(s.earned, [2]);
  });

  test('a constellation just finished is revealed instead of the next one', () async {
    await solve({1: 3, 2: 2});
    await cubit.load(finished: 'c1');
    final s = cubit.state;
    expect(s.completed, isTrue);
    expect(s.current!.id, 'c1');
    expect(s.earned, [3, 2]);
    expect(s.previous, isNull);
    expect(s.next!.id, 'c2');
    // 5 of 6 stars is golden at 80 %, and golden pays double.
    expect(s.golden, isTrue);
    expect(s.reward, 100);
    expect(s.level, 3);

    await cubit.load();
    expect(cubit.state.completed, isFalse);
    expect(cubit.state.current!.id, 'c2');
  });

  test('a normal constellation pays the normal reward', () async {
    await solve({1: 1, 2: 1});
    await cubit.load(finished: 'c1');
    expect(cubit.state.golden, isFalse);
    expect(cubit.state.reward, 50);
  });

  test('only a constellation that is really finished can be revealed', () async {
    await solve({1: 3, 2: 3});
    await cubit.load(finished: 'c2');
    expect(cubit.state.completed, isFalse);
    expect(cubit.state.current!.id, 'c2');
    await cubit.load(finished: 'nowhere');
    expect(cubit.state.completed, isFalse);
  });

  test('loading again after a win shows the new progress', () async {
    await cubit.load();
    expect(cubit.state.level, 1);
    await solve({1: 2});
    await cubit.load();
    expect(cubit.state.level, 2);
    expect(cubit.state.earned, [2]);
  });

  test('the word of a solved level is the level\'s answer', () {
    expect(cubit.wordOf(1), 'ستاره');
    expect(cubit.wordOf(3), 'آسمان');
  });
}
