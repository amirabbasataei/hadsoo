import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hadsoo/core/router/app_router.dart';
import 'package:hadsoo/features/splash/ui/splash_page.dart';
import 'package:hadsoo/features/splash/ui/splash_screen.dart';
import 'package:hadsoo/features/splash/ui/splash_timeline.dart';

import '../../helpers/design_comparator.dart';
import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';

const _gameMarker = Key('game');

Future<void> _pumpSplash(WidgetTester tester, {Future<void>? ready}) async {
  final appReady = ready ?? Future<void>.value();
  tester.view
    ..physicalSize = const Size(411, 914)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: AppRoutes.splash,
            builder: (context, state) => SplashPage(ready: appReady),
          ),
          GoRoute(
            path: AppRoutes.game,
            builder: (context, state) => const SizedBox(key: _gameMarker),
          ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    goldenFileComparator = DesignComparator(
      Uri.parse('test/design_golden_test.dart'),
    );
  });

  // Frames of the design's splash, rendered from its own HTML at these times:
  // the first frame (what the native splash must match), the logo popping in,
  // the tagline and loader rising in, a tile mid-flip, the loader at 60 %, and
  // the tiles hopping.
  const frames = [0, 600, 1500, 1600, 3000, 4300];
  for (final ms in frames) {
    designTest('splash at $ms ms matches the design', (tester) async {
      await _pumpSplash(tester);
      await tester.pump(Duration(milliseconds: ms));
      await expectLater(
        find.byType(SplashScreen),
        matchesGoldenFile('design_reference/splash_$ms.png'),
      );
    });
  }

  testWidgets('opens the game once the loader has finished', (tester) async {
    await _pumpSplash(tester);
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(
      Duration(milliseconds: (SplashTimeline.handoff * 1000).round() - 100),
    );
    expect(find.byKey(_gameMarker), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byKey(_gameMarker), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('waits for the app to be ready before opening the game', (
    tester,
  ) async {
    final ready = Completer<void>();
    await _pumpSplash(tester, ready: ready.future);

    await tester.pump(const Duration(seconds: 6));
    expect(find.byKey(_gameMarker), findsNothing);
    expect(find.byType(SplashScreen), findsOneWidget);

    ready.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(_gameMarker), findsOneWidget);
  });
}
