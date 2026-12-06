// What the drafts share: the app's pieces of the natural style, under the short
// names the drafts use.
import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/theme/app_text.dart';
import 'package:hadsoo/core/theme/night_colors.dart';

export 'package:hadsoo/core/widgets/coin_badge.dart';
export 'package:hadsoo/core/widgets/dusk_sheet.dart';
export 'package:hadsoo/core/widgets/paper_button.dart';
export 'package:hadsoo/core/widgets/round_icon.dart';
export 'package:hadsoo/core/widgets/spark_star.dart';
export 'package:hadsoo/core/widgets/star_canvas.dart';

const inkText = NightColors.ink;
const mutedText = NightColors.muted;
const hairline = NightColors.hairline;
const nightInk = NightColors.paperInk;
const starWhite = NightColors.starWhite;
const atlasBlue = NightColors.starBlue;
const atlasGold = NightColors.brass;

TextStyle mockupStyle(
  double size, {
  Color color = inkText,
  FontWeight weight = FontWeight.w400,
  double height = 1.3,
}) => AppText.night(size, color: color, weight: weight, height: height);
