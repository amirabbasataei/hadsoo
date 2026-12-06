import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/widgets/sky_image.dart';
import 'package:hadsoo/features/levels/cubit/sky_map_state.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';
import 'package:hadsoo/features/levels/ui/sky_map_screen.dart';

/// The shipped constellations.
Constellations loadConstellations() => Constellations.fromJson(
  File('assets/config/constellations.json').readAsStringSync(),
);

/// The map as it stands when the next level to play is [level] and every
/// solved level earned [stars] stars (or the number [earnedOf] gives).
SkyMapState skyMapAt(
  Constellations constellations,
  int level, {
  int stars = 2,
  bool finished = false,
  bool completed = false,
  bool golden = false,
  int coins = 350,
}) {
  final all = constellations.all;
  final current = constellations.starOf(level).constellation;
  final index = all.indexOf(current);
  final solved = finished || completed
      ? current.stars.length
      : level - current.fromLevel;
  final previous = index > 0 ? all[index - 1] : null;
  return SkyMapState(
    coins: coins,
    level: level,
    finished: finished,
    sky: constellations.skyOf(current),
    current: current,
    earned: List.filled(solved, stars),
    previous: completed ? null : previous,
    previousEarned: List.filled(previous?.stars.length ?? 0, stars),
    next: index < all.length - 1 ? all[index + 1] : null,
    completed: completed,
    golden: golden,
    reward: golden ? 100 : 50,
  );
}

/// Shows the sky map for [state] on a phone of the given [size].
Future<void> pumpSkyMap(
  WidgetTester tester,
  SkyMapState state, {
  Size size = const Size(411, 914),
  VoidCallback? onPlay,
  VoidCallback? onContinue,
  VoidCallback? onAlbum,
  Animation<double>? tracing,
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
        child: SkyMapScreen(
          state: state,
          wordOf: (level) => 'کلمه$level',
          onPlay: onPlay ?? () {},
          onContinue: onContinue ?? () {},
          onAlbum: onAlbum ?? () {},
          tracing: tracing,
        ),
      ),
    ),
  );
  // Image decoding needs real time, which the test clock does not give.
  await tester.runAsync(
    () => precacheImage(
      SkyImage.mountains,
      tester.element(find.byType(SkyMapScreen)),
    ),
  );
  await tester.pump();
}
