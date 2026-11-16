import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/game/ui/game_page.dart';
import '../../features/splash/ui/splash_page.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const game = '/game';
}

GoRouter buildRouter({required Future<void> ready}) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => SplashPage(ready: ready),
    ),
    GoRoute(
      path: AppRoutes.game,
      // The splash and the game share the same sky, so the game just fades in.
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        transitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
        child: const GamePage(),
      ),
    ),
  ],
);
