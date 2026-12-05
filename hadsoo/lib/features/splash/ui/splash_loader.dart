import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/keycap.dart';
import '../../../core/widgets/outer_shadow.dart';
import '../../../core/widgets/sequence.dart';
import 'glass_box.dart';
import 'splash_timeline.dart';

/// The panel at the bottom: [Strings.splashWord] fills in tile by tile with the
/// mint flip of the game, then hops, while a percentage counts up.
class SplashLoader extends StatelessWidget {
  const SplashLoader({super.key, required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => GlassBox(
    width: 300,
    radius: 24,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    fill: const Color.fromRGBO(20, 12, 56, .62),
    border: const Color.fromRGBO(255, 255, 255, .16),
    shadow: const BoxShadow(
      color: Color.fromRGBO(8, 4, 32, .45),
      offset: Offset(0, 12),
      blurRadius: 30,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: Strings.splashLoadingLabel,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 44,
              child: SequenceBuilder(
                sequence: clock,
                builder: (context, t) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < Strings.splashWord.length; i++)
                      _LoaderTile(
                        letter: Strings.splashWord[i],
                        fill: SplashTimeline.tileFill(t, i),
                        flipDegrees: SplashTimeline.tileFlip(t, i),
                        lift: SplashTimeline.tileLift(t, i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 20,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Strings.splashLoading,
                style: AppText.ui(
                  size: 13,
                  color: const Color.fromRGBO(255, 255, 255, .88),
                ),
              ),
              _Percent(clock: clock),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: Text(
            Strings.splashVersion,
            style: AppText.ui(
              size: 11,
              weight: FontWeight.w600,
              height: 14 / 11,
              color: const Color.fromRGBO(255, 255, 255, .62),
            ),
          ),
        ),
      ],
    ),
  );
}

/// One 40x40 tile that turns from a dark slot into a mint keycap as [fill]
/// goes 0 -> 1.
class _LoaderTile extends StatelessWidget {
  const _LoaderTile({
    required this.letter,
    required this.fill,
    required this.flipDegrees,
    required this.lift,
  });

  static const _radius = 11.0;
  static const _slot = Color.fromRGBO(18, 10, 58, .5);

  final String letter;
  final double fill;
  final double flipDegrees;
  final double lift;

  @override
  Widget build(BuildContext context) => Transform(
    alignment: Alignment.center,
    transform: Matrix4.identity()
      ..setEntry(3, 2, -1 / 220)
      ..rotateX(flipDegrees * math.pi / 180)
      ..translateByDouble(0, -lift, 0, 1),
    child: SizedBox(
      width: 40,
      height: 40,
      child: CustomPaint(
        painter: OuterShadowPainter(
          radius: _radius,
          shadows: [
            BoxShadow(
              color: AppColors.mintEdge.withValues(alpha: fill),
              offset: Offset(0, 4 * fill),
            ),
          ],
        ),
        foregroundPainter: InsetShadowPainter(
          radius: _radius,
          offsetY: lerpDouble(3, 2, fill)!,
          blur: lerpDouble(6, 0, fill)!,
          color: Color.lerp(
            const Color.fromRGBO(0, 0, 0, .35),
            const Color.fromRGBO(255, 255, 255, .45),
            fill,
          )!,
          inset: 1.5,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(_slot, AppColors.mint, fill),
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              color: const Color.fromRGBO(255, 255, 255, .2),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              letter,
              style: AppText.ui(
                size: 22,
                weight: FontWeight.w800,
                color: Color.lerp(
                  AppColors.mintInk.withValues(alpha: 0),
                  AppColors.mintInk,
                  fill,
                )!,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The percentage. Its cell is as wide as «۱۰۰٪», and the label sits at the
/// start of it, so it does not jump as the number grows.
class _Percent extends StatelessWidget {
  const _Percent({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final style = AppText.ui(
      size: 13,
      weight: FontWeight.w900,
      color: AppColors.gold,
    );
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        ExcludeSemantics(
          child: Opacity(
            opacity: 0,
            child: Text(Strings.percent(100), style: style),
          ),
        ),
        SequenceBuilder(
          sequence: clock,
          builder: (context, t) =>
              Text(Strings.percent(SplashTimeline.progress(t)), style: style),
        ),
      ],
    );
  }
}
