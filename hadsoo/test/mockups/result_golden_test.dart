import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../../tool/sky/night_sky.dart';
import '../helpers/design_harness.dart';
import '../helpers/fonts.dart';
import 'lost_mockup.dart';
import 'mockup_harness.dart';
import 'win_mockup.dart';

void main() {
  late ui.Image sky;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    sky = await renderNightSky(landscape: Landscape.desert);
  });

  // 5-letter rewards: 3 stars and 30 coins up to the third guess, 1 and 10 on
  // the sixth.
  for (final (stars, guesses, coins) in [(3, 3, 30), (1, 6, 10)]) {
    designTest(
      'win draft with $stars stars',
      (tester) => expectDraft(
        tester,
        'win_${stars}_stars',
        WinMockup(sky: sky, stars: stars, guesses: guesses, coins: coins),
      ),
    );
  }

  const names = {
    LostMoment.canBuy: 'lost',
    LostMoment.noCoins: 'lost_no_coins',
    LostMoment.afterExtra: 'lost_after_extra',
  };
  for (final MapEntry(key: moment, value: name) in names.entries) {
    designTest(
      'loss draft: $name',
      (tester) => expectDraft(tester, name, LostMockup(moment, sky: sky)),
    );
  }
}
