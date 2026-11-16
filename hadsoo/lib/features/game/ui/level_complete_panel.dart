import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/coin_icon.dart';
import '../../../core/widgets/keycap.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/sparkle.dart';
import '../../../core/widgets/star_icon.dart';
import '../../../core/utils/persian_digits.dart';
import '../../../data/words/level_config.dart';
import 'level_complete_art.dart';
import 'level_complete_buttons.dart';
import 'win_timeline.dart';

/// Height from the top of the panel to the centre of its reward coin; the
/// flying coins start there.
const levelCompleteCoinOffset = 269.0;

/// Ribbon, stars, solved word, reward and buttons shown when a level is won.
class LevelCompletePanel extends StatelessWidget {
  const LevelCompletePanel({
    super.key,
    required this.sequence,
    required this.level,
    required this.word,
    required this.guesses,
    required this.reward,
    required this.onNext,
  });

  final Animation<double> sequence;
  final int level;
  final String word;
  final int guesses;
  final LevelReward reward;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => SequenceBuilder(
    sequence: sequence,
    builder: (context, t) => Fx(
      opacity: WinTimeline.panelOpacity(t),
      dy: WinTimeline.panelDy(t),
      scale: WinTimeline.panelScale(t),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: -138,
            height: 460,
            child: OverflowBox(
              maxWidth: 460,
              child: Fx(
                opacity: WinTimeline.raysOpacity(t),
                scale: WinTimeline.raysScale(t),
                child: Transform.rotate(
                  angle: t / 16 * 2 * math.pi,
                  child: const CustomPaint(
                    size: Size.square(460),
                    painter: RaysPainter(),
                  ),
                ),
              ),
            ),
          ),
          _body(t),
          Positioned(
            top: -25,
            left: -16,
            width: 383,
            height: 56,
            child: LevelRibbon(text: Strings.levelComplete(level)),
          ),
          const Positioned(
            left: -9,
            top: 99,
            child: Sparkle(outer: 9, inner: 2, period: 2.8, delay: 0),
          ),
          const Positioned(
            right: -7,
            top: 143,
            child: Sparkle(outer: 7, inner: 1.56, period: 3.3, delay: -1.1),
          ),
          const Positioned(
            left: -5,
            bottom: 113,
            child: Sparkle(outer: 6, inner: 1.33, period: 3.1, delay: -2),
          ),
          const Positioned(
            right: -9,
            bottom: 73,
            child: Sparkle(outer: 8, inner: 1.78, period: 2.6, delay: -.6),
          ),
        ],
      ),
    ),
  );

  Widget _body(double t) => CustomPaint(
    foregroundPainter: const PanelRingsPainter(),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.gold, width: 3),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A2C8E), Color(0xFF241A64)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(5, 2, 25, .55),
            offset: Offset(0, 24),
            blurRadius: 50,
          ),
          BoxShadow(color: Color.fromRGBO(255, 170, 140, .35), blurRadius: 46),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stars(t),
          const SizedBox(height: 6),
          _rise(
            t,
            0,
            SizedBox(
              height: 26,
              child: Center(
                child: Text(
                  Strings.solvedIn(reward.stars, guesses),
                  style: AppText.ui(
                    size: 18,
                    weight: FontWeight.w900,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _rise(
            t,
            1,
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                for (final letter in word.split('')) _WordTile(letter),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _rise(t, 2, _rewardRow()),
          const SizedBox(height: 18),
          SizedBox(
            width: 305,
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: NextLevelButton(t: t, onTap: onNext),
                ),
                ShareButton(t: t),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _rise(double t, int step, Widget child) => Fx(
    opacity: WinTimeline.riseOpacity(t, step),
    dy: WinTimeline.riseDy(t, step),
    child: child,
  );

  Widget _stars(double t) {
    const slots = [
      (198.5, 26.0, 66.0, 14.0),
      (108.5, 0.0, 88.0, 0.0),
      (40.5, 26.0, 66.0, -14.0),
    ];
    return SizedBox(
      width: 305,
      height: 104,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < 3; i++)
            Positioned(
              left: slots[i].$1,
              top: slots[i].$2,
              width: slots[i].$3,
              height: slots[i].$3,
              child: Transform.rotate(
                angle: slots[i].$4 * math.pi / 180,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: StarIcon(
                        size: slots[i].$3,
                        style: StarStyle.slotEmpty,
                      ),
                    ),
                    if (i < reward.stars) ...[
                      Positioned.fill(
                        child: Fx(
                          opacity: WinTimeline.burstOpacity(t, i),
                          scale: WinTimeline.burstScale(t, i),
                          child: CustomPaint(painter: const StarBurstPainter()),
                        ),
                      ),
                      Positioned.fill(
                        child: Semantics(
                          label: Strings.star(i + 1),
                          child: Fx(
                            opacity: WinTimeline.starOpacity(t, i),
                            dy: WinTimeline.starDy(t, i),
                            scale: WinTimeline.starScale(t, i),
                            rotation:
                                WinTimeline.starDegrees(t, i) * math.pi / 180,
                            child: StarIcon(
                              size: slots[i].$3,
                              style: StarStyle.panelGold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _rewardRow() => SizedBox(
    height: 52,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            Strings.reward,
            textAlign: TextAlign.center,
            style: AppText.ui(
              size: 14,
              color: const Color.fromRGBO(255, 255, 255, .78),
            ),
          ),
        ),
        SizedBox(
          width: 72,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '+${reward.coins.fa}',
              textAlign: TextAlign.center,
              style: AppText.display(
                size: 34,
                color: AppColors.gold,
                shadows: const [
                  Shadow(color: Color(0xFF7A3E06), offset: Offset(0, 2)),
                ],
              ),
            ),
          ),
        ),
        const CoinIcon(size: 40),
      ],
    ),
  );
}

class _WordTile extends StatelessWidget {
  const _WordTile(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) => Keycap(
    width: 38,
    height: 38,
    radius: 10,
    depth: 3,
    color: AppColors.mint,
    edge: AppColors.mintEdge,
    child: Text(
      letter,
      style: AppText.ui(
        size: 21,
        weight: FontWeight.w800,
        color: AppColors.mintInk,
      ),
    ),
  );
}
