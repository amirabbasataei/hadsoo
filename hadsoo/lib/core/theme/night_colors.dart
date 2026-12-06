import 'package:flutter/painting.dart';

/// Colors of the night-sky style: smoked glass over a real sky, paper buttons
/// and mineral colors for scored letters.
abstract final class NightColors {
  /// Top of the sky images, shown until they are decoded.
  static const skyTop = Color(0xFF04060D);

  static const ink = Color(0xFFEDF1FA);
  static const muted = Color(0xFF93A0BA);
  static const hairline = Color(0x2EDCE6FF);
  static const paper = Color(0xFFE9E2D0);
  static const paperInk = Color(0xFF080D18);
  static const brass = Color(0xFFE6C58A);

  // Smoked glass
  static const glass = Color(0x66080D18);

  /// Darker glass for text that can lie over the bright parts of a landscape.
  static const smoke = Color(0xE6090B12);
  static const sheet = Color(0xC7090B12);
  static const warning = Color(0x99E0806F);

  // The quiet button beside a paper one
  static const quietFill = Color(0x14DCE6FF);
  static const quietBorder = Color(0x55DCE6FF);

  // Letter tiles
  static const typedFill = Color(0xA61A2233);
  static const typedBorder = Color(0x99DCE6FF);

  // Keys
  static const keyFill = Color(0x2BDCE6FF);
  static const keyBorder = Color(0x1FDCE6FF);
  static const keyAbsentInk = Color(0xFF6C768D);
  static const deleteFill = Color(0x1FDCE6FF);

  // Scored faces, top and bottom: turquoise stone, ochre, slate and, for a
  // hinted letter, lapis.
  static const turquoise = Color(0xFF2F8F83);
  static const turquoiseDeep = Color(0xFF1D6A63);
  static const ochre = Color(0xFFB78A49);
  static const ochreDeep = Color(0xFF8C6531);
  static const slate = Color(0xE6272C3A);
  static const slateDeep = Color(0xE61B1F2B);
  static const lapis = Color(0xFF45689C);
  static const lapisDeep = Color(0xFF2C4673);
  static const scoredBorder = Color(0x33FFFFFF);
  static const faceShadow = Color(0x66000000);

  // Stars and coins
  static const starWhite = Color(0xFFEAF0FF);
  static const starBlue = Color(0xFFA9C4E8);
  static const starLight = Color(0xFFF3DDAE);
  static const starGlow = Color(0x99E6C58A);
  static const coinLight = Color(0xFFF1DAA6);
  static const coinDark = Color(0xFF9C7A3D);
  static const coinStamp = Color(0x995E461C);
}
