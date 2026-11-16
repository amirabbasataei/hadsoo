import 'package:flutter/painting.dart';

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

  static TextStyle display({
    required double size,
    required Color color,
    double height = 1,
    List<Shadow>? shadows,
  }) => TextStyle(
    fontFamily: _lalezar,
    fontSize: size,
    fontWeight: FontWeight.w400,
    color: color,
    height: height,
    shadows: shadows,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
