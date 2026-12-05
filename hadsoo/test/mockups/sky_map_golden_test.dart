import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../helpers/design_harness.dart';
import '../helpers/fonts.dart';
import 'mockup_harness.dart';
import 'night_sky.dart';
import 'sky_map_mockup.dart';

void main() {
  late ui.Image sky;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    sky = await renderNightSky();
  });

  for (final moment in SkyMapMoment.values) {
    designTest(
      'sky map draft: ${moment.name}',
      (tester) => expectDraft(
        tester,
        'sky_map_${moment.name}',
        SkyMapMockup(moment, sky: sky),
      ),
    );
  }
}
