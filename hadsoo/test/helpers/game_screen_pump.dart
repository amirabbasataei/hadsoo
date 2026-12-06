import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/widgets/sky_image.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/ui/game_screen.dart';

/// Shows the game screen for [state] on a phone of the given [size]. [seconds]
/// freezes the level-complete sequence at that time.
Future<void> pumpGameScreen(
  WidgetTester tester,
  GameState state, {
  Size size = const Size(411, 914),
  double? seconds,
  VoidCallback? onNext,
  VoidCallback? onExtraGuess,
  VoidCallback? onRestart,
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
        child: GameScreen(
          state: state,
          sequence: seconds == null ? null : AlwaysStoppedAnimation(seconds),
          onLetter: (_) {},
          onDelete: () {},
          onSubmit: () {},
          onBack: () {},
          onHint: () {},
          onShowCategory: () {},
          onNext: onNext ?? () {},
          onExtraGuess: onExtraGuess ?? () {},
          onRestart: onRestart ?? () {},
        ),
      ),
    ),
  );
  // Image decoding needs real time, which the test clock does not give.
  await tester.runAsync(
    () =>
        precacheImage(SkyImage.desert, tester.element(find.byType(GameScreen))),
  );
  await tester.pump();
}
