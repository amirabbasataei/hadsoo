import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/coin_badge.dart';
import 'package:hadsoo/core/widgets/paper_button.dart';
import 'package:hadsoo/features/levels/ui/constellation_painter.dart';
import 'package:hadsoo/features/levels/ui/sky_map_canvas.dart';
import 'package:hadsoo/features/levels/ui/sky_map_sheet.dart';

import '../../helpers/fonts.dart';
import '../../helpers/sky_map_pump.dart';

const _sizes = [Size(360, 640), Size(360, 800), Size(411, 914)];

/// The tap target of a star: a button named after its level.
Finder _star(int level) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      w.properties.button == true &&
      w.properties.label == Strings.level(level),
);

void main() {
  final constellations = loadConstellations();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  for (final size in _sizes) {
    final name = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('the map fits $name from a fresh install to the last star', (
      tester,
    ) async {
      for (final level in [1, 17, 143, 312]) {
        // Overflows fail the test by themselves.
        await pumpSkyMap(
          tester,
          skyMapAt(constellations, level, finished: level == 312),
          size: size,
        );
        final screen = Offset.zero & size;
        final canvas = tester.getRect(find.byType(SkyMapCanvas));
        final sheet = tester.getRect(find.byType(SkyMapSheet));
        final coins = tester.getRect(find.byType(CoinBadge));
        expect(screen.contains(coins.topLeft), isTrue);
        expect(screen.contains(coins.bottomRight), isTrue);
        expect(canvas.top, greaterThanOrEqualTo(coins.bottom));
        expect(canvas.bottom, lessThanOrEqualTo(sheet.top + 1));
        expect(sheet.bottom, size.height);
        // The map keeps room to read the constellation.
        expect(canvas.height, greaterThanOrEqualTo(300));
        if (level != 312) {
          final button = tester.getRect(find.byType(PaperButton));
          expect(button.height, greaterThanOrEqualTo(48));
          expect(button.bottom, lessThanOrEqualTo(size.height));
          expect(find.text(Strings.continueLevel(level)), findsOneWidget);
        }
      }
    });

    testWidgets('no constellation reaches its neighbours at $name', (
      tester,
    ) async {
      // The stars of the middle constellation keep out of the corners where the
      // small ones stand, so every shape that is drawn has to leave them free.
      // (The placeholders of phases 8 and 9 do not yet.)
      await pumpSkyMap(tester, skyMapAt(constellations, 1), size: size);
      final layout = SkyMapLayout(
        tester.getSize(find.byType(SkyMapCanvas)),
        atEnd: true,
      );
      for (final c in constellations.all.where((c) => c.figure != null)) {
        for (var i = 0; i < c.stars.length; i++) {
          final at = layout.main.topLeft +
              ConstellationPainter.starAt(c, i, layout.main.size);
          for (final corner in [layout.before, layout.after]) {
            expect(
              corner.inflate(8).contains(at),
              isFalse,
              reason: 'star $i of ${c.id} is inside a corner at $name',
            );
          }
        }
      }
    });
  }

  testWidgets('tapping the next star or the button plays the level', (
    tester,
  ) async {
    final played = <int>[];
    final state = skyMapAt(constellations, 17);
    await pumpSkyMap(tester, state, onPlay: () => played.add(state.level));
    await tester.tap(_star(17));
    await tester.tap(find.text(Strings.continueLevel(17)));
    expect(played, [17, 17]);
  });

  testWidgets('a locked star does nothing', (tester) async {
    var played = 0;
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, 17),
      onPlay: () => played++,
    );
    expect(_star(18), findsNothing);
    expect(_star(20), findsNothing);
    expect(played, 0);
  });

  testWidgets('a solved star opens its word and a tap closes it', (
    tester,
  ) async {
    var played = 0;
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, 17, stars: 3),
      onPlay: () => played++,
    );
    await tester.tap(_star(13));
    await tester.pump();
    expect(find.text('کلمه13'), findsOneWidget);
    expect(find.text(Strings.level(13)), findsOneWidget);

    await tester.tapAt(const Offset(30, 450));
    await tester.pump();
    expect(find.text('کلمه13'), findsNothing);
    expect(played, 0);
  });

  testWidgets('with everything solved there is no level to start', (
    tester,
  ) async {
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, 312, stars: 3, finished: true),
    );
    expect(find.byType(PaperButton), findsNothing);
    expect(find.text(Strings.skyFinished), findsOneWidget);
    expect(_star(312), findsOneWidget);
  });
}
