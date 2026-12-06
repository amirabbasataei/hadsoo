import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/spark_star.dart';
import '../../levels/data/constellations.dart';
import '../../levels/ui/constellation_painter.dart';
import '../data/letter_state.dart';
import 'stone_face.dart';
import 'win_timeline.dart';

/// The solved word, one tile per letter, all in the color of a right guess.
class SolvedWord extends StatelessWidget {
  const SolvedWord(this.word, {super.key});

  final String word;

  @override
  Widget build(BuildContext context) => Semantics(
    label: word,
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: [
        for (final letter in word.split(''))
          StoneFace(
            width: 44,
            height: 44,
            radius: 9,
            markSize: 8,
            mineral: Mineral.of(LetterState.correct),
            child: Text(letter, style: AppText.night(20, weight: FontWeight.w600)),
          ),
      ],
    ),
  );
}

/// The stars the level earned, dropping in one by one beside the empty ones.
class EarnedStars extends StatelessWidget {
  const EarnedStars({super.key, required this.stars, required this.t});

  final int stars;

  /// Time in the win sequence.
  final double t;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Strings.earnedStars(stars),
    excludeSemantics: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 18,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            // The middle star stands higher than its neighbours.
            padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SparkStar(lit: false, size: i == 1 ? 46 : 34),
                if (i < stars)
                  Fx(
                    opacity: WinTimeline.starOpacity(t, i),
                    scale: WinTimeline.starScale(t, i),
                    child: SparkStar(lit: true, size: i == 1 ? 46 : 34),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The level's constellation with its new star lighting up, and a caption
/// saying how much of it is lit.
class WonSky extends StatelessWidget {
  const WonSky({
    super.key,
    required this.constellation,
    required this.earned,
    required this.t,
  });

  final Constellation constellation;

  /// Stars earned on the constellation's levels so far, the new one last.
  final List<int> earned;
  final double t;

  @override
  Widget build(BuildContext context) {
    final ignition = WinTimeline.ignition(t);
    return Opacity(
      opacity: WinTimeline.skyOpacity(t),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = box.biggest;
                final at = ConstellationPainter.starAt(
                  constellation,
                  earned.length - 1,
                  size,
                );
                final scale = ConstellationPainter.boxIn(size).width / 380;
                // The label goes above the star, or below a star near the top.
                final above = at.dy > 60 * scale + 20;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: ConstellationPainter(
                        constellation: constellation,
                        earned: earned,
                        ignition: ignition,
                        // The sky map reveals the figure of a finished one.
                        revealFigure: false,
                      ),
                    ),
                    Positioned(
                      left: at.dx - 50,
                      width: 100,
                      top: above ? at.dy - 46 * scale : at.dy + 30 * scale,
                      child: Opacity(
                        opacity: ignition,
                        child: Text(
                          Strings.newStar,
                          textAlign: TextAlign.center,
                          style: AppText.night(
                            11,
                            color: NightColors.brass,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Text(
              Strings.starsLit(earned.length, constellation.stars.length),
              textAlign: TextAlign.center,
              style: AppText.night(12),
            ),
          ),
        ],
      ),
    );
  }
}
