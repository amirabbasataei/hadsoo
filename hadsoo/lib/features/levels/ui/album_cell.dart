import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/album_state.dart';
import 'constellation_painter.dart';

/// A constellation in the album: its figure once finished, «؟؟؟» before.
/// Golden ones have a brass frame and name.
class AlbumCell extends StatelessWidget {
  const AlbumCell({
    super.key,
    required this.entry,
    required this.side,
    required this.onTap,
  });

  final AlbumEntry entry;
  final double side;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final finished = entry.finished;
    final name = finished ? entry.constellation.name : Strings.hidden;
    final cell = SizedBox(
      width: side,
      child: Column(
        spacing: 6,
        children: [
          Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: NightColors.glass,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: entry.golden
                    ? NightColors.brass.withValues(alpha: .7)
                    : NightColors.hairline,
              ),
            ),
            child: finished
                ? Padding(
                    padding: const EdgeInsets.all(6),
                    child: CustomPaint(
                      painter: ConstellationPainter(
                        constellation: entry.constellation,
                        earned: entry.earned,
                        golden: entry.golden,
                        scale: .6,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      Strings.hidden,
                      style: AppText.night(20, color: NightColors.muted),
                    ),
                  ),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.night(
              12,
              color: entry.golden
                  ? NightColors.brass
                  : finished
                  ? NightColors.ink
                  : NightColors.muted,
              weight: finished ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
    return finished ? Tappable(label: name, onTap: onTap, child: cell) : cell;
  }
}
