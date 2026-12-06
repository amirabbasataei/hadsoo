import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/game/ui/game_page.dart';
import '../../features/levels/ui/album_page.dart';
import '../../features/levels/ui/sky_map_page.dart';
import '../../features/splash/ui/splash_page.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const map = '/map';
  static const album = '/album';
  static const game = '/game/:level';

  static String gameFor(int level) => '/game/$level';
}

GoRouter buildRouter({required Future<void> ready}) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => SplashPage(ready: ready),
    ),
    GoRoute(
      path: AppRoutes.map,
      pageBuilder: (context, state) => _fadePage(state, const SkyMapPage()),
    ),
    GoRoute(
      path: AppRoutes.album,
      pageBuilder: (context, state) => _fadePage(state, const AlbumPage()),
    ),
    GoRoute(
      path: AppRoutes.game,
      pageBuilder: (context, state) => _fadePage(
        state,
        GamePage(level: int.tryParse(state.pathParameters['level']!) ?? 1),
      ),
    ),
  ],
);

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondary, child) =>
          FadeTransition(opacity: animation, child: child),
      child: child,
    );
