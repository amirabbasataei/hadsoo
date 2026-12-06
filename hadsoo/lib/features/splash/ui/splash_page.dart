import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/desert_sky.dart';
import 'splash_screen.dart';
import 'splash_timeline.dart';

/// The first screen. It plays the splash once and, when the app is ready,
/// opens the game.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.ready});

  /// The game opens only after this completes, however short the splash.
  final Future<void> ready;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  /// Its value is the time in seconds since the splash started.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (SplashTimeline.handoff * 1000).round()),
    upperBound: SplashTimeline.handoff,
  );

  @override
  void initState() {
    super.initState();
    _playThenLeave();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decoded while the splash plays, so the game opens with its sky in place.
    precacheImage(DesertSky.image, context);
  }

  Future<void> _playThenLeave() async {
    await Future.wait([_clock.forward(), widget.ready]);
    if (mounted) context.go(AppRoutes.game);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SplashScreen(clock: _clock);
}
