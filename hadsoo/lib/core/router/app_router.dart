import 'package:go_router/go_router.dart';

import '../../features/game/ui/game_page.dart';

abstract final class AppRoutes {
  static const game = '/';
}

GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.game,
      builder: (context, state) => const GamePage(),
    ),
  ],
);
