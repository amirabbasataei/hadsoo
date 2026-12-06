import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/svg_icon.dart';
import '../data/letter_state.dart';

/// The look of a scored face: a mineral color and a shape in the corner, so
/// color is not the only cue.
class Mineral {
  const Mineral(
    this.top,
    this.bottom,
    this.mark,
    this.markColor, {
    this.markScale = 1,
  });

  factory Mineral.of(LetterState state) => switch (state) {
    LetterState.correct => const Mineral(
      NightColors.turquoise,
      NightColors.turquoiseDeep,
      AppIcons.check,
      NightColors.ink,
    ),
    LetterState.present => const Mineral(
      NightColors.ochre,
      NightColors.ochreDeep,
      AppIcons.ring,
      NightColors.ink,
    ),
    LetterState.absent => const Mineral(
      NightColors.slate,
      NightColors.slateDeep,
      AppIcons.cross,
      NightColors.muted,
    ),
  };

  /// A letter revealed by a hint.
  static const hint = Mineral(
    NightColors.lapis,
    NightColors.lapisDeep,
    AppIcons.hint,
    NightColors.ink,
    // The bulb has more detail than the other marks.
    markScale: 1.35,
  );

  final Color top, bottom;
  final SvgIconData mark;
  final Color markColor;
  final double markScale;
}

/// A face shared by tiles and keys: smoked glass until it has a [mineral].
class StoneFace extends StatelessWidget {
  const StoneFace({
    super.key,
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
    this.mineral,
    this.fill = NightColors.glass,
    this.border = NightColors.hairline,
    this.markSize = 9,
    this.markOpacity = 1,
    this.shadow = dropShadow,
  });

  static const dropShadow = BoxShadow(
    color: NightColors.faceShadow,
    offset: Offset(0, 3),
    blurRadius: 7,
  );

  final double width, height, radius, markSize, markOpacity;
  final Widget child;
  final Mineral? mineral;

  /// Used while there is no [mineral].
  final Color fill, border;

  /// Cast by a scored face.
  final BoxShadow shadow;

  @override
  Widget build(BuildContext context) {
    final scored = mineral;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: scored == null ? fill : null,
        gradient: scored == null
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [scored.top, scored.bottom],
              ),
        border: Border.all(
          color: scored == null ? border : NightColors.scoredBorder,
        ),
        boxShadow: scored == null ? null : [shadow],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(child: child),
          if (scored != null && markOpacity > 0)
            PositionedDirectional(
              top: 4,
              start: 4,
              child: Opacity(
                opacity: markOpacity,
                child: SvgIcon(
                  scored.mark,
                  size: markSize * scored.markScale,
                  color: scored.markColor,
                  strokeWidth: 2.2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
