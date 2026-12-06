import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../data/letter_state.dart';
import 'stone_face.dart';

enum TileKind { empty, active, typed, hint, correct, present, absent }

TileKind tileKindOf(LetterState state) => switch (state) {
  LetterState.correct => TileKind.correct,
  LetterState.present => TileKind.present,
  LetterState.absent => TileKind.absent,
};

/// One tile of the board.
class LetterTile extends StatelessWidget {
  const LetterTile({
    super.key,
    required this.kind,
    this.letter = '',
    this.shadow,
    this.markOpacity = 1,
  });

  static const size = 56.0;

  final TileKind kind;
  final String letter;

  /// Replaces the drop shadow of a scored tile (the winning row glows).
  final BoxShadow? shadow;
  final double markOpacity;

  @override
  Widget build(BuildContext context) {
    final (mineral, meaning) = switch (kind) {
      TileKind.correct => (
        Mineral.of(LetterState.correct),
        Strings.letterCorrect,
      ),
      TileKind.present => (
        Mineral.of(LetterState.present),
        Strings.letterPresent,
      ),
      TileKind.absent => (Mineral.of(LetterState.absent), Strings.letterAbsent),
      TileKind.hint => (Mineral.hint, Strings.letterHint),
      TileKind.empty || TileKind.active || TileKind.typed => (null, null),
    };
    final typed = kind == TileKind.typed;
    final face = StoneFace(
      width: size,
      height: size,
      radius: 10,
      markSize: 10,
      markOpacity: markOpacity,
      mineral: mineral,
      fill: typed ? NightColors.typedFill : NightColors.glass,
      border: switch (kind) {
        TileKind.active => NightColors.brass,
        TileKind.typed => NightColors.typedBorder,
        _ => NightColors.hairline,
      },
      shadow: shadow ?? StoneFace.dropShadow,
      child: Text(
        letter,
        style: AppText.night(
          25,
          weight: FontWeight.w600,
          color: kind == TileKind.absent ? NightColors.muted : NightColors.ink,
        ),
      ),
    );
    if (letter.isEmpty) return face;
    return Semantics(
      label: meaning == null ? letter : '$letter، $meaning',
      excludeSemantics: true,
      child: face,
    );
  }
}
