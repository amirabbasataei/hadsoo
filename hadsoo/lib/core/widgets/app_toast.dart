import 'package:flutter/widgets.dart';

import '../theme/app_text.dart';
import '../theme/night_colors.dart';

/// Short message in a dark capsule with a warm red rim.
class AppToast extends StatelessWidget {
  const AppToast(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: NightColors.smoke,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: NightColors.warning),
    ),
    child: Text(text, style: AppText.night(13, weight: FontWeight.w600)),
  );
}
