import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../../tool/sky/night_sky.dart';
import '../helpers/design_harness.dart';
import '../helpers/fonts.dart';
import 'desert_game_mockup.dart';
import 'mockup_harness.dart';

void main() {
  late ui.Image sky;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    sky = await renderNightSky(landscape: Landscape.desert);
  });

  designTest(
    'game screen draft over the desert',
    (tester) => expectDraft(tester, 'game_desert', DesertGameMockup(sky: sky)),
  );
}
