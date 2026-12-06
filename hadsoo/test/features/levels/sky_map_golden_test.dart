import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/levels/ui/sky_map_screen.dart';

import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';
import '../../helpers/sky_map_pump.dart';

void main() {
  final constellations = loadConstellations();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> expectGolden(WidgetTester tester, String name) => expectLater(
    find.byType(SkyMapScreen),
    matchesGoldenFile('goldens/$name.png'),
  );

  designTest('a fresh install', (tester) async {
    await pumpSkyMap(tester, skyMapAt(constellations, 1, coins: 350));
    await expectGolden(tester, 'sky_map_fresh');
  });

  // Level 17: the sixth star of the cypress, with the pomegranate finished
  // before it (the approved draft, test/mockups/goldens/sky_map_playing.png).
  designTest('mid-constellation', (tester) async {
    await pumpSkyMap(tester, skyMapAt(constellations, 17));
    await expectGolden(tester, 'sky_map_playing');
  });

  designTest('a solved star shows its word and stars', (tester) async {
    await pumpSkyMap(tester, skyMapAt(constellations, 17, stars: 3));
    await tester.tap(find.bySemanticsLabel('مرحله ۱۳'));
    await tester.pump();
    await expectGolden(tester, 'sky_map_solved_star');
  });

  designTest('every level solved', (tester) async {
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, 312, stars: 3, finished: true),
    );
    await expectGolden(tester, 'sky_map_finished');
  });
}
