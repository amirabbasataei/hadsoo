import 'package:flutter/painting.dart';

/// Colors from the Twilight design.
abstract final class AppColors {
  static const skyBase = Color(0xFF2C2276);

  // Keycap tiles and keys
  static const ivory = Color(0xFFFFF7EC);
  static const ivoryEdge = Color(0xFFBBA6DE);
  static const ink = Color(0xFF2A1B5E);

  static const mint = Color(0xFF3FD69A);
  static const mintEdge = Color(0xFF1C9965);
  static const mintInk = Color(0xFF08392A);

  static const amber = Color(0xFFFFC64A);
  static const amberEdge = Color(0xFFD98A12);
  static const amberInk = Color(0xFF4A2600);

  static const hint = Color(0xFF9FD8FF);
  static const hintEdge = Color(0xFF4B93D1);
  static const hintInk = Color(0xFF0E2F52);

  static const absent = Color(0xFF6E6890);
  static const absentEdge = Color(0xFF4B4668);
  static const absentInk = Color(0xFFEDEBF5);
  static const keyAbsent = Color(0xFF5A5480);
  static const keyAbsentEdge = Color(0xFF3E3960);
  static const keyAbsentInk = Color(0xFFDCD9EC);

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
  static const glassFill = Color.fromRGBO(255, 255, 255, .14);
  static const glassBorder = Color.fromRGBO(255, 255, 255, .32);
  static const pillFill = Color.fromRGBO(20, 12, 56, .55);
  static const pillBorder = Color.fromRGBO(255, 255, 255, .14);
  static const keyboardTray = Color.fromRGBO(20, 12, 56, .72);
  static const socketFill = Color.fromRGBO(18, 10, 58, .38);
  static const socketBorder = Color.fromRGBO(255, 255, 255, .2);
  static const dim = Color.fromRGBO(12, 7, 40, .62);
  static const shadow = Color.fromRGBO(10, 5, 40, .35);
  static const titleShadow = Color(0xFF1B1150);
}
