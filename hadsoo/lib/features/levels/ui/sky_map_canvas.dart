import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/star_canvas.dart';
import '../../../core/widgets/tappable.dart';
import '../cubit/sky_map_state.dart';
import '../data/constellations.dart';
import 'constellation_painter.dart';
import 'hidden_constellation_painter.dart';

/// Stars and strokes of the small constellations are not shrunk with them, or
/// they would be too faint to see.
const _smallScale = .75;

/// The size of a touch target around a star.
const _touch = 48.0;

/// Where the three constellations stand on a map of a given size: the one being
/// worked on in the middle, the finished one in the bottom corner and the
/// hidden one in the top corner, at the end side of the screen.
class SkyMapLayout {
  SkyMapLayout(Size size, {required bool atEnd}) {
    final side = math.min(size.width, size.height);
    main = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side * .9,
      height: side * .9,
    );
    final small = math.min(size.width * .26, size.height * .2);
    final x = atEnd ? 8.0 : size.width - 8 - small;
    before = Rect.fromLTWH(x, size.height - 28 - small, small, small);
    after = Rect.fromLTWH(x, 4, small, small);
  }

  late final Rect main, before, after;
}
/// The constellation being worked on in the middle, the finished one before it
/// small in one corner and the hidden one after it small in the other, joined
/// by dotted lines. Tapping the next star plays it; tapping a solved star asks
/// [onSolved] to show it.
class SkyMapCanvas extends StatelessWidget {
  const SkyMapCanvas({
    super.key,
    required this.state,
    required this.onPlay,
    required this.onSolved,
    this.tracing,
  });

  final SkyMapState state;
  final VoidCallback onPlay;

  /// Called with the level of the solved star that was tapped.
  final ValueChanged<int> onSolved;

  /// How far a constellation just finished has been traced, from 0 to 1.
  final double? tracing;

  @override
  Widget build(BuildContext context) {
    final current = state.current!;
    final previous = state.previous;
    final next = state.next;
    final atEnd = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final layout = SkyMapLayout(size, atEnd: atEnd);
        final main = layout.main, before = layout.before, after = layout.after;

        Offset at(Constellation c, Rect rect, int i) =>
            rect.topLeft + ConstellationPainter.starAt(c, i, rect.size);
        final playing = state.earned.length;
        final star = at(current, main, math.min(playing, current.stars.length - 1));
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ChainPainter([
                  if (previous != null)
                    (
                      at(previous, before, previous.stars.length - 1),
                      at(current, main, 0),
                    ),
                  if (next != null)
                    (
                      at(current, main, current.stars.length - 1),
                      at(next, after, 0),
                    ),
                ]),
              ),
            ),
            if (next != null) ...[
              Positioned.fromRect(
                rect: after,
                child: CustomPaint(
                  painter: HiddenConstellationPainter(
                    next,
                    scale: _smallScale,
                  ),
                ),
              ),
              _Caption(after, Strings.unknown, NightColors.muted),
            ],
            if (previous != null) ...[
              Positioned.fromRect(
                rect: before,
                child: CustomPaint(
                  painter: ConstellationPainter(
                    constellation: previous,
                    earned: state.previousEarned,
                    scale: _smallScale,
                  ),
                ),
              ),
              _Caption(before, previous.name, NightColors.ink),
            ],
            Positioned.fromRect(
              rect: main,
              child: CustomPaint(
                painter: ConstellationPainter(
                  constellation: current,
                  earned: state.earned,
                  golden: state.completed && state.golden,
                  tracing: state.completed ? tracing : null,
                ),
              ),
            ),
            if (!state.finished && !state.completed)
              _LevelLabel(
                level: state.level,
                star: star,
                // The label goes on the side with more room.
                onRight: star.dx < size.width / 2,
                width: size.width,
              ),
            for (var i = 0; i <= playing && i < current.stars.length; i++)
              Positioned(
                left: at(current, main, i).dx - _touch / 2,
                top: at(current, main, i).dy - _touch / 2,
                width: _touch,
                height: _touch,
                child: Tappable(
                  label: Strings.level(current.fromLevel + i),
                  onTap: i == playing
                      ? onPlay
                      : () => onSolved(current.fromLevel + i),
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A name under a small constellation.
class _Caption extends StatelessWidget {
  const _Caption(this.rect, this.text, this.color);

  final Rect rect;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: rect.left - 10,
    width: rect.width + 20,
    top: rect.bottom,
    child: Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.night(11, color: color.withValues(alpha: .85)),
    ),
  );
}

/// The number of the level being played, beside its star.
class _LevelLabel extends StatelessWidget {
  const _LevelLabel({
    required this.level,
    required this.star,
    required this.onRight,
    required this.width,
  });

  final int level;
  final Offset star;

  /// Whether the label stands to the right of the star, or to its left.
  final bool onRight;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: onRight ? star.dx + 30 : null,
      right: onRight ? null : width - star.dx + 30,
      top: star.dy - 9,
      child: IgnorePointer(
        child: Text(
          Strings.level(level),
          style: AppText.night(
            12,
            color: NightColors.brass,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The dotted lines that join the constellations one to the next.
class _ChainPainter extends CustomPainter {
  const _ChainPainter(this.links);

  final List<(Offset, Offset)> links;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b) in links) {
      StarCanvas.dotted(canvas, a, b, .4);
    }
  }

  @override
  bool shouldRepaint(_ChainPainter old) => !listEquals(old.links, links);
}
