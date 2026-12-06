import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../cubit/album_state.dart';
import 'constellation_painter.dart';

/// A finished constellation up close: its figure, story and score.
class AlbumDetail extends StatelessWidget {
  const AlbumDetail({super.key, required this.entry});

  final AlbumEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = entry.constellation;
    final story = c.story;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: NightColors.smoke,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: entry.golden
              ? NightColors.brass.withValues(alpha: .6)
              : NightColors.hairline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: ConstellationPainter(
                constellation: c,
                earned: entry.earned,
                golden: entry.golden,
              ),
            ),
          ),
          Text(
            entry.golden ? '${c.name}  ·  ${Strings.goldenMark}' : c.name,
            textAlign: TextAlign.center,
            style: AppText.night(
              24,
              color: entry.golden ? NightColors.brass : NightColors.ink,
              weight: FontWeight.w600,
            ),
          ),
          if (story != null)
            Text(
              story,
              textAlign: TextAlign.center,
              style: AppText.night(13, color: NightColors.muted, height: 1.8),
            ),
          Text(
            Strings.score(entry.totalStars, entry.possibleStars),
            textAlign: TextAlign.center,
            style: AppText.night(13),
          ),
        ],
      ),
    );
  }
}
