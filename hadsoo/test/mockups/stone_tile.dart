// Letter tiles and keys of the natural style: smoked glass and mineral colors.
import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/widgets/app_icons.dart';
import 'package:hadsoo/core/widgets/svg_icon.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';

import 'mockup_ui.dart';

const brass = Color(0xFFE6C58A);

/// Top and bottom color of a scored face: turquoise stone, ochre, slate.
(Color, Color) mineral(LetterState state) => switch (state) {
  LetterState.correct => (const Color(0xFF2F8F83), const Color(0xFF1D6A63)),
  LetterState.present => (const Color(0xFFB78A49), const Color(0xFF8C6531)),
  LetterState.absent => (const Color(0xE6272C3A), const Color(0xE61B1F2B)),
};

/// A face shared by tiles and keys: its fill, border and corner mark.
class StoneFace extends StatelessWidget {
  const StoneFace({
    super.key,
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
    this.state,
    this.fill = const Color(0x59080D18),
    this.border = hairline,
    this.markSize = 9,
  });

  final double width, height, radius, markSize;
  final Widget child;
  final LetterState? state;
  final Color fill, border;

  @override
  Widget build(BuildContext context) {
    final scored = state;
    final colors = scored == null ? null : mineral(scored);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: colors == null ? fill : null,
        gradient: colors == null
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.$1, colors.$2],
              ),
        border: Border.all(
          color: colors == null ? border : const Color(0x33FFFFFF),
        ),
        boxShadow: colors == null
            ? null
            : const [
                BoxShadow(
                  color: Color(0x66000000),
                  offset: Offset(0, 3),
                  blurRadius: 7,
                ),
              ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(child: child),
          // A shape for each result, so color is not the only cue.
          if (scored != null)
            PositionedDirectional(
              top: 4,
              start: 4,
              child: SvgIcon(
                switch (scored) {
                  LetterState.correct => AppIcons.check,
                  LetterState.present => AppIcons.ring,
                  LetterState.absent => AppIcons.cross,
                },
                size: markSize,
                color: scored == LetterState.absent ? mutedText : inkText,
                strokeWidth: 2.2,
              ),
            ),
        ],
      ),
    );
  }
}

class StoneTile extends StatelessWidget {
  const StoneTile({
    super.key,
    this.letter = '',
    this.state,
    this.current = false,
  });

  final String letter;
  final LetterState? state;

  /// The tile the next letter goes into.
  final bool current;

  @override
  Widget build(BuildContext context) {
    final typed = state == null && letter.isNotEmpty;
    return StoneFace(
      width: 56,
      height: 56,
      radius: 10,
      markSize: 10,
      state: state,
      fill: typed ? const Color(0xA61A2233) : const Color(0x66080D18),
      border: current
          ? brass
          : typed
          ? const Color(0x99DCE6FF)
          : hairline,
      child: Text(
        letter,
        style: mockupStyle(
          25,
          weight: FontWeight.w600,
          color: state == LetterState.absent ? mutedText : inkText,
        ),
      ),
    );
  }
}
