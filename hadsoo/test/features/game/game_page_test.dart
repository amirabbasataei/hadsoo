import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hadsoo/core/audio/audio_service.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';
import 'package:hadsoo/features/game/cubit/game_cubit.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';
import 'package:hadsoo/features/game/ui/game_page.dart';

import '../../helpers/fonts.dart';

const _config = '''
{
  "startingCoins": 350, "hintCost": 25, "toastMillis": 1600, "extraGuessCost": 20,
  "bands": [{"fromLevel": 1, "toLevel": 2, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 6, "tiers": [
    {"upToGuess": 3, "stars": 3, "coins": 30},
    {"upToGuess": 5, "stars": 2, "coins": 20},
    {"upToGuess": 6, "stars": 1, "coins": 10}
  ]}}
}''';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final getIt = GetIt.instance;
    await getIt.reset();
    getIt
      ..registerSingleton(LevelConfig.fromJson(_config))
      ..registerSingleton(
        const WordLists(
          {
            5: WordList(
              answers: ['ستاره', 'مهتاب'],
              guesses: {'ستاره', 'مهتاب'},
            ),
          },
          {'ستاره': 'طبیعت', 'مهتاب': 'طبیعت'},
        ),
      )
      ..registerSingleton(db)
      ..registerSingleton(AudioService())
      ..registerFactory<GameCubit>(
        () => GameCubit(getIt(), getIt(), getIt(), getIt()),
      );
  });

  tearDown(() async {
    await GetIt.instance.reset();
    await db.close();
  });

  testWidgets('playing level 1 to a win shows the level complete panel', (
    tester,
  ) async {
    await loadAppFonts();
    tester.view
      ..physicalSize = const Size(411, 914)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(size: Size(411, 914)),
          child: GamePage(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    Finder key(String label) => find.descendant(
      of: find.byType(GameKeyboard),
      matching: find.text(label),
    );

    expect(find.text(Strings.level(1)), findsOneWidget);
    expect(find.text(Strings.guessesLeft(6)), findsOneWidget);

    await tester.tap(find.text(Strings.showCategory));
    await tester.pump();
    expect(find.text(Strings.category('طبیعت')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(Strings.hint));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    expect(find.text('۳۲۵'), findsOneWidget); // 350 - 25 coins

    for (final letter in 'تاره'.split('')) {
      await tester.tap(key(letter));
    }
    await tester.tap(key(Strings.submit));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));

    expect(find.text(Strings.levelComplete(1)), findsOneWidget);
    expect(find.text(Strings.solvedIn(3, 1)), findsOneWidget);
    expect(find.text(Strings.nextLevel), findsOneWidget);
    expect(find.text('۳۵۵'), findsOneWidget); // 350 - 25 hint + 30 win

    await tester.tap(find.text(Strings.nextLevel));
    await tester.pump();
    await tester.pump();
    expect(find.text(Strings.level(2)), findsOneWidget);
    expect(find.text(Strings.levelComplete(1)), findsNothing);
    expect(find.text(Strings.showCategory), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
