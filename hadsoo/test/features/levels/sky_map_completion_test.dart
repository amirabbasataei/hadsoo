import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/coin_badge.dart';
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

  // The cypress is levels 11 to 20.
  const last = 20;

  Future<void> expectGolden(WidgetTester tester, String name) => expectLater(
    find.byType(SkyMapScreen),
    matchesGoldenFile('goldens/$name.png'),
  );

  designTest('a finished constellation is revealed', (tester) async {
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, last, completed: true, stars: 2),
      tracing: const AlwaysStoppedAnimation(1),
    );
    await expectGolden(tester, 'sky_map_completed');
  });

  designTest('a golden constellation is revealed in gold', (tester) async {
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, last, completed: true, golden: true, stars: 3),
      tracing: const AlwaysStoppedAnimation(1),
    );
    await expectGolden(tester, 'sky_map_golden');
  });

  designTest('the links are drawn one after another', (tester) async {
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, last, completed: true, stars: 2),
      tracing: const AlwaysStoppedAnimation(.3),
    );
    await expectGolden(tester, 'sky_map_tracing');
  });

  testWidgets('the name, score and reward wait for the figure', (tester) async {
    final clock = ValueNotifier<double>(.4);
    final tracing = _Clock(clock);
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, last, completed: true, stars: 3, golden: true),
      tracing: tracing,
    );
    // While the figure is traced the reward is not yet in the counter.
    expect(find.text('۳۵۰'), findsNothing);
    expect(find.text('۲۵۰'), findsOneWidget);
    final sheet = tester.widget<Opacity>(
      find.ancestor(
        of: find.text(Strings.continueJourney),
        matching: find.byType(Opacity),
      ),
    );
    expect(sheet.opacity, 0);

    clock.value = 1;
    await tester.pump();
    expect(find.text('۳۵۰'), findsOneWidget);
    expect(find.text(Strings.prize(100)), findsOneWidget);
    expect(find.text(Strings.score(30, 30)), findsOneWidget);
    expect(find.byType(CoinBadge), findsOneWidget);
  });

  testWidgets('continue leaves the reveal', (tester) async {
    var continued = 0;
    await pumpSkyMap(
      tester,
      skyMapAt(constellations, last, completed: true),
      tracing: const AlwaysStoppedAnimation(1),
      onContinue: () => continued++,
    );
    await tester.tap(find.text(Strings.continueJourney));
    expect(continued, 1);
  });

  for (final size in [const Size(360, 640), const Size(411, 914)]) {
    testWidgets('the reveal fits ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      await pumpSkyMap(
        tester,
        skyMapAt(constellations, last, completed: true, golden: true),
        size: size,
        tracing: const AlwaysStoppedAnimation(1),
      );
      expect(
        tester.getRect(find.text(Strings.continueJourney)).bottom,
        lessThanOrEqualTo(size.height),
      );
    });
  }
}

/// An animation that follows a notifier.
class _Clock extends Animation<double>
    with AnimationLocalListenersMixin, AnimationLocalStatusListenersMixin {
  _Clock(this._value) {
    _value.addListener(notifyListeners);
  }

  final ValueNotifier<double> _value;

  @override
  double get value => _value.value;

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  void didRegisterListener() {}

  @override
  void didUnregisterListener() {}
}
