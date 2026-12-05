import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/widgets/info_pill.dart';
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
      child: InfoPill(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        spacing: 0,
        children: [Text(text)],
      ),
    );
    return shown ? chip : Tappable(label: text, onTap: onShow, child: chip);
  }
}
