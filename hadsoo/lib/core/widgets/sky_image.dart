import 'package:flutter/widgets.dart';

import '../theme/night_colors.dart';

/// A night sky image. It covers whatever size it is given and keeps the horizon
/// by cropping from the top and the sides.
class SkyImage extends StatelessWidget {
  const SkyImage(this.image, {super.key});

  /// Written by test/sky/sky_assets_test.dart.
  static const desert = AssetImage('assets/sky/desert.jpg');
  static const mountains = AssetImage('assets/sky/mountains.jpg');

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => ColoredBox(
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