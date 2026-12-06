import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// The night sky over the dunes. It covers whatever size it is given and keeps
/// the horizon by cropping from the top and the sides.
class DesertSky extends StatelessWidget {
  const DesertSky({super.key});

  /// Written by test/sky/sky_assets_test.dart.
  static const image = AssetImage('assets/sky/desert.jpg');

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: NightColors.skyTop,
    child: Image(
      image: image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}
