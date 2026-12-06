import 'package:flutter/painting.dart';

import 'night_colors.dart';

/// Text styles. Line heights use CSS-style even leading so text sits in its
/// box the way the design shows it.
abstract final class AppText {
  static const _vazir = 'Vazirmatn';
  static const _lalezar = 'Lalezar';

  static TextStyle ui({
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w700,
    double height = 1,
  }) => TextStyle(
    fontFamily: _vazir,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Text of the night-sky style: lighter and airier than [ui].
  static TextStyle night(
    double size, {
    Color color = NightColors.ink,
    FontWeight weight = FontWeight.w400,
    double height = 1.3,
  }) => ui(size: size, color: color, weight: weight, height: height);

  /// Give either a [color] or a [foreground] paint (outlined or gradient text).
  static TextStyle display({
    required double size,
    Color? color,
    Paint? foreground,
    double height = 1,
    List<Shadow>? shadows,
  }) => TextStyle(
    fontFamily: _lalezar,
    fontSize: size,
    fontWeight: FontWeight.w400,
    color: color,
    foreground: foreground,
    height: height,
    shadows: shadows,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
