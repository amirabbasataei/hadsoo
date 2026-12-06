import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/glass_pill.dart';
import '../../../core/widgets/tappable.dart';

/// The free category hint: closed until tapped, then it names the category.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.shown,
    required this.onShow,
  });

  final String category;
  final bool shown;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final text = shown ? Strings.category(category) : Strings.showCategory;
    // The padding makes the touch target taller than the pill.
    final chip = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: GlassPill(
        height: 32,
        padding: 16,
        fill: NightColors.smoke,
        child: Text(text, style: AppText.night(13, weight: FontWeight.w600)),
      ),
    );
    return shown ? chip : Tappable(label: text, onTap: onShow, child: chip);
  }
}
