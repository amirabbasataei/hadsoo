import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sky_background.dart';
import 'splash_glow.dart';
import 'splash_loader.dart';
import 'splash_logo.dart';
import 'splash_stars.dart';
import 'splash_tagline.dart';
import 'splash_timeline.dart';

/// The splash for a given [clock] (seconds since it started). It is laid out
/// for the design's 411x914 frame: the wordmark group is centered at 361/914
/// of the height and the loader sits 56 above the bottom.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.clock});

  final Animation<double> clock;

  static const _designHeight = 914.0;
  static const _groupCenter = 361.0;
  static const _loaderBottom = 56.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return DefaultTextStyle(
      style: AppText.ui(size: 14, color: const Color(0xFFFFFFFF)),
      child: ColoredBox(
        color: AppColors.skyBase,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final center = constraints.maxHeight * _groupCenter / _designHeight;
            final centerX = constraints.maxWidth / 2;
            return Stack(
              children: [
                const Positioned.fill(child: SkyBackground()),
                const Positioned.fill(child: SplashConstellations()),
                ShootingStar(
                  clock: clock,
                  origin: const Offset(330, 70),
                  degrees: 150,
                  length: 110,
                  period: 5,
                  delay: 1.5,
                ),
                ShootingStar(
                  clock: clock,
                  origin: const Offset(200, 214),
                  degrees: 152,
                  length: 80,
                  period: 7,
                  delay: 4,
                ),
                Positioned(
                  left: centerX - SplashHalo.size / 2,
                  top: center - SplashHalo.size / 2,
                  child: SplashHalo(clock: clock),
                ),
                Positioned(
                  left: centerX - SplashRays.size / 2,
                  top: center - SplashRays.size / 2,
                  child: SplashRays(clock: clock),
                ),
                _Centered(
                  top: center - 77,
                  child: SplashLogo(clock: clock),
                ),
                _Centered(
                  top: center + 117,
                  child: _Rise(
                    clock: clock,
                    delay: SplashTimeline.taglineDelay,
                    child: const SplashTagline(),
                  ),
                ),
                Positioned(
                  bottom: _loaderBottom + bottomInset,
                  left: 0,
                  right: 0,
                  child: _Rise(
                    clock: clock,
                    delay: SplashTimeline.loaderDelay,
                    child: Center(child: SplashLoader(clock: clock)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Centers [child] across the screen at [top], shrinking it if the screen is
/// narrower than it is.
class _Centered extends StatelessWidget {
  const _Centered({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    top: top,
    left: 0,
    right: 0,
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );
}

/// Fades [child] in while it rises 14 px, starting after [delay] seconds.
class _Rise extends StatelessWidget {
  const _Rise({required this.clock, required this.delay, required this.child});

  final Animation<double> clock;
  final double delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: clock,
    builder: (context, t) => Fx(
      opacity: SplashTimeline.riseOpacity(t, delay),
      dy: SplashTimeline.riseDy(t, delay),
      child: child,
    ),
  );
}
