import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/sky_image.dart';
import 'splash_screen.dart';
import 'splash_timeline.dart';

/// The first screen. It plays the splash once and, when the app is ready,
/// opens the sky map.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.ready});

  /// The map opens only after this completes, however short the splash.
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
    // Decoded while the splash plays, so the map and the game open with their
    // sky in place.
    precacheImage(SkyImage.mountains, context);
    precacheImage(SkyImage.desert, context);
  }

  Future<void> _playThenLeave() async {
    await Future.wait([_clock.forward(), widget.ready]);
    if (mounted) context.go(AppRoutes.map);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SplashScreen(clock: _clock);
}
