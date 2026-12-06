import 'package:flutter/painting.dart';

/// Colors of the earlier Twilight design, still used by the splash and the
/// level-complete and out-of-guesses panels.
abstract final class AppColors {
  static const skyBase = Color(0xFF2C2276);

  // Keycaps
  static const ivory = Color(0xFFFFF7EC);
  static const ivoryEdge = Color(0xFFBBA6DE);
  static const ink = Color(0xFF2A1B5E);

  static const mint = Color(0xFF3FD69A);
  static const mintEdge = Color(0xFF1C9965);
  static const mintInk = Color(0xFF08392A);

  // Actions
  static const coral = Color(0xFFEF4A6E);
  static const coralEdge = Color(0xFFA8264A);
  static const coralTop = Color(0xFFFF6A86);
  static const coralBottom = Color(0xFFE23A62);
  static const ribbonFold = Color(0xFFA3214A);
  static const ribbonShade = Color(0xFF6E1230);
  static const ribbonText = Color(0xFF8F1A3D);

  // Reward gold
  static const gold = Color(0xFFFFD36B);
  static const goldDeep = Color(0xFFB86E0A);
  static const goldLight = Color(0xFFFFE68C);
  static const starTop = Color(0xFFFFF0A8);
  static const starMid = Color(0xFFFFC63D);
  static const starBottom = Color(0xFFF2921C);
  static const coinBottom = Color(0xFFF3A21F);
  static const coinStar = Color(0xFFC27A0E);
  static const coinRing = Color(0xFFFFF2B8);

  // Glass and panels
  static const glassBorder = Color.fromRGBO(255, 255, 255, .32);
  static const pillFill = Color.fromRGBO(20, 12, 56, .55);
  static const keyboardTray = Color.fromRGBO(20, 12, 56, .72);
  static const dim = Color.fromRGBO(12, 7, 40, .62);
}
