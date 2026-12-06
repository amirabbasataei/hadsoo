import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/sky_image.dart';
import 'package:hadsoo/data/database/app_database.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/levels/cubit/album_cubit.dart';
import 'package:hadsoo/features/levels/cubit/album_state.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';
import 'package:hadsoo/features/levels/ui/album_cell.dart';
import 'package:hadsoo/features/levels/ui/album_screen.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';
import '../../helpers/sky_map_pump.dart';

const _config = '''
{
  "startingCoins": 0, "hintCost": 40, "toastMillis": 50, "extraGuessCost": 70,
  "constellationReward": 50, "goldenReward": 100, "goldenPercent": 80,
  "bands": [{"fromLevel": 1, "toLevel": 6, "wordLength": 5}],
  "wordLengths": {"5": {"maxGuesses": 6, "tiers": [
    {"upToGuess": 6, "stars": 1, "coins": 10}
  ]}}
}''';

const _constellations = '''
{"skies": [
  {"id": "a", "name": "A", "constellations": [
    {"id": "c1", "fromLevel": 1, "toLevel": 2,
     "stars": [[0.2, 0.3], [0.7, 0.6]], "links": [[0, 1]]},
    {"id": "c2", "fromLevel": 3, "toLevel": 4,
     "stars": [[0.2, 0.3], [0.7, 0.6]], "links": [[0, 1]]}
  ]},
  {"id": "b", "name": "B", "constellations": [
    {"id": "c3", "fromLevel": 5, "toLevel": 6,
     "stars": [[0.5, 0.2], [0.5, 0.8]], "links": [[0, 1]]}
  ]}
]}''';

/// The album of the shipped constellations when the first [finished] of them
/// are done; the cypress (the second one) is golden.
AlbumState _album(Constellations constellations, int finished) {
  var number = 0;
  return AlbumState(
    skies: [
      for (final sky in constellations.skies)
        AlbumSky(
          sky: sky,
          entries: [
            for (final c in sky.constellations)
              () {
                final done = number++ < finished;
                final golden = done && c.id == 'sarv';
                return AlbumEntry(
                  constellation: c,
                  earned: List.filled(done ? c.stars.length : 0, golden ? 3 : 2),
                  golden: golden,
                );
              }(),
          ],
        ),
    ],
  );
}

void main() {
  group('the album cubit', () {
    late AppDatabase db;
    late AlbumCubit cubit;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      cubit = AlbumCubit(
        LevelConfig.fromJson(_config),
        Constellations.fromJson(_constellations),
        db,
      );
    });

    tearDown(() async {
      await cubit.close();
      await db.close();
    });

    Future<void> solve(Map<int, int> stars) async {
      for (final MapEntry(key: level, value: n) in stars.entries) {
        await db.recordWin(level: level, stars: n, coins: 0, startingCoins: 0);
      }
    }

    test('lists every sky and constellation, all locked on a fresh install', () async {
      await cubit.load();
      final s = cubit.state;
      expect([for (final k in s.skies) k.entries.length], [2, 1]);
      expect(s.total, 3);
      expect(s.finished, 0);
      expect(s.skies.expand((k) => k.entries).every((e) => !e.finished), isTrue);
    });

    test('a constellation is finished once all its levels are solved', () async {
      await solve({1: 3, 2: 2, 3: 1});
      await cubit.load();
      final [a, b] = cubit.state.skies.first.entries;
      expect(a.finished, isTrue);
      expect(a.earned, [3, 2]);
      expect(a.totalStars, 5);
      expect(b.finished, isFalse);
      expect(b.earned, [1]);
      expect(cubit.state.finished, 1);
    });

    test('golden means 80 % of the stars, and only for finished ones', () async {
      await solve({1: 3, 2: 2, 3: 1, 4: 1, 5: 3});
      await cubit.load();
      final [a, b] = cubit.state.skies.first.entries;
      expect(a.golden, isTrue); // 5 of 6
      expect(b.golden, isFalse); // 2 of 6
      expect(cubit.state.skies.last.entries.single.golden, isFalse);
    });
  });

  group('the album screen', () {
    final constellations = loadConstellations();

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await loadAppFonts();
    });

    Future<void> pumpAlbum(
      WidgetTester tester,
      AlbumState state, {
      Size size = const Size(411, 914),
      VoidCallback? onBack,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(size: size),
            child: AlbumScreen(state: state, onBack: onBack ?? () {}),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          SkyImage.mountains,
          tester.element(find.byType(AlbumScreen)),
        ),
      );
      await tester.pump();
    }

    Future<void> expectGolden(WidgetTester tester, String name) =>
        expectLater(find.byType(AlbumScreen), matchesGoldenFile('goldens/$name.png'));

    designTest('a fresh install: everything is «؟؟؟»', (tester) async {
      await pumpAlbum(tester, _album(constellations, 0));
      await expectGolden(tester, 'album_fresh');
    });

    designTest('some constellations finished, one of them golden', (
      tester,
    ) async {
      await pumpAlbum(tester, _album(constellations, 3));
      await expectGolden(tester, 'album_progress');
    });

    designTest('a finished constellation opens with its story', (tester) async {
      await pumpAlbum(tester, _album(constellations, 3));
      await tester.tap(find.text('سرو'));
      await tester.pump();
      await expectGolden(tester, 'album_detail');
    });

    testWidgets('only finished constellations open, and a tap closes them', (
      tester,
    ) async {
      await pumpAlbum(tester, _album(constellations, 2));
      // Cells further down are built when scrolled to.
      expect(find.text(Strings.hidden), findsWidgets);
      await tester.tap(find.text(Strings.hidden).first, warnIfMissed: false);
      await tester.pump();
      expect(find.text(Strings.score(20, 30)), findsNothing);

      await tester.tap(find.text('انار'));
      await tester.pump();
      expect(find.text(Strings.score(20, 30)), findsOneWidget);
      expect(find.text('انار'), findsNWidgets(2));

      await tester.tapAt(const Offset(10, 880));
      await tester.pump();
      expect(find.text(Strings.score(20, 30)), findsNothing);
    });

    testWidgets('golden ones are named as such when opened', (tester) async {
      await pumpAlbum(tester, _album(constellations, 2));
      await tester.tap(find.text('سرو'));
      await tester.pump();
      expect(find.text('سرو  ·  ${Strings.goldenMark}'), findsOneWidget);
    });

    testWidgets('back leaves the album', (tester) async {
      var left = 0;
      await pumpAlbum(tester, _album(constellations, 0), onBack: () => left++);
      await tester.tap(find.bySemanticsLabel(Strings.back));
      expect(left, 1);
    });

    for (final size in [const Size(360, 640), const Size(411, 914)]) {
      testWidgets('three cells fit a row at ${size.width.toInt()}', (
        tester,
      ) async {
        await pumpAlbum(tester, _album(constellations, 3), size: size);
        final cells = find.byType(AlbumCell);
        expect(cells, findsWidgets);
        final first = tester.getRect(cells.first);
        expect(first.left, greaterThanOrEqualTo(0));
        expect(first.right, lessThanOrEqualTo(size.width));
        expect(first.width, greaterThanOrEqualTo(90));
      });
    }
  });
}
