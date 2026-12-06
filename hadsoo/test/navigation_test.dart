import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hadsoo/core/audio/audio_service.dart';
import 'package:hadsoo/core/router/app_router.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/data/words/word_lists.dart';
import 'package:hadsoo/features/game/cubit/game_cubit.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';
import 'package:hadsoo/features/levels/cubit/sky_map_cubit.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';
import 'package:hadsoo/features/levels/ui/sky_map_screen.dart';
import 'package:hadsoo/features/splash/ui/splash_screen.dart';
import 'package:hadsoo/features/splash/ui/splash_timeline.dart';

import 'helpers/fonts.dart';

const _config = '''
{
  "startingCoins": 350, "hintCost": 25, "toastMillis": 1600, "extraGuessCost": 20, "constellationReward": 50, "goldenReward": 100, "goldenPercent": 80,
  "bands": [{"fromLevel": 1, "toLevel": 3, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 6, "tiers": [
    {"upToGuess": 6, "stars": 1, "coins": 10}
  ]}}
}''';

const _constellations = '''
{"skies": [{"id": "s", "name": "n", "constellations": [
  {"id": "c", "fromLevel": 1, "toLevel": 3,
   "stars": [[0.2, 0.3], [0.5, 0.7], [0.8, 0.4]], "links": [[0, 1], [1, 2]]}
]}]}''';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final getIt = GetIt.instance;
    await getIt.reset();
    final config = LevelConfig.fromJson(_config);
    getIt
      ..registerSingleton(config)
      ..registerSingleton(
        const WordLists(
          {
            5: WordList(
              answers: ['ستاره', 'مهتاب', 'ساحره'],
              guesses: {'ستاره', 'مهتاب', 'ساحره'},
            ),
          },
          {'ستاره': 'طبیعت', 'مهتاب': 'طبیعت', 'ساحره': 'طبیعت'},
        ),
      )
      ..registerSingleton(Constellations.fromJson(_constellations))
      ..registerSingleton(db)
      ..registerSingleton(AudioService())
      ..registerFactory<GameCubit>(
        () => GameCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
      )
      ..registerFactory<SkyMapCubit>(
        () => SkyMapCubit(getIt(), getIt(), getIt(), getIt()),
      );
  });

  tearDown(() async {
    await GetIt.instance.reset();
    await db.close();
  });

  testWidgets('splash, sky map, a level, and back to the map', (tester) async {
    await loadAppFonts();
    tester.view
      ..physicalSize = const Size(411, 914)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        routerConfig: buildRouter(ready: Future.value()),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(
      Duration(milliseconds: (SplashTimeline.handoff * 1000).round() + 100),
    );
    await settle();

    // The sky map comes first, on the first level.
    expect(find.byType(SkyMapScreen), findsOneWidget);
    expect(find.text(Strings.continueLevel(1)), findsOneWidget);

    await tester.tap(find.text(Strings.continueLevel(1)));
    await settle();
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text(Strings.level(1)), findsOneWidget);

    // Level 1 is won while the game is open; the map shows it on return.
    await tester.runAsync(
      () =>
          db.recordWin(level: 1, stars: 3, coins: 30, startingCoins: 350),
    );
    await tester.tap(find.bySemanticsLabel(Strings.back));
    await settle();
    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(SkyMapScreen), findsOneWidget);
    expect(find.text(Strings.continueLevel(2)), findsOneWidget);
    expect(find.text(Strings.ofTotal(1, 3)), findsWidgets);

    await tester.tap(find.text(Strings.continueLevel(2)));
    await settle();
    expect(find.text(Strings.level(2)), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('finishing a constellation shows it on the map, and only once', (
    tester,
  ) async {
    await loadAppFonts();
    tester.view
      ..physicalSize = const Size(411, 914)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() async {
      await db.recordWin(level: 1, stars: 3, coins: 30, startingCoins: 350);
      await db.recordWin(level: 2, stars: 3, coins: 30, startingCoins: 350);
    });
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        routerConfig: buildRouter(ready: Future.value()),
      ),
    );
    await tester.pump(
      Duration(milliseconds: (SplashTimeline.handoff * 1000).round() + 100),
    );
    await settle();
    await tester.tap(find.text(Strings.continueLevel(3)));
    await settle();

    Finder key(String label) => find.descendant(
      of: find.byType(GameKeyboard),
      matching: find.text(label),
    );
    for (final letter in 'ساحره'.split('')) {
      await tester.tap(key(letter));
    }
    await tester.tap(key(Strings.submit));
    await settle();
    await tester.pump(const Duration(seconds: 8));

    // 350 + 30 + 30 + 10 for the last level + 50 for the constellation (7 of 9
    // stars is not golden).
    await tester.tap(find.text(Strings.seeConstellation));
    await settle();
    expect(find.byType(SkyMapScreen), findsOneWidget);
    expect(find.text(Strings.prize(50)), findsOneWidget);
    expect(find.text('۴۷۰'), findsOneWidget);

    await tester.tap(find.text(Strings.continueJourney));
    await settle();
    expect(find.text(Strings.prize(50)), findsNothing);
    expect(find.text(Strings.continueJourney), findsNothing);
    expect(find.text('۴۷۰'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}