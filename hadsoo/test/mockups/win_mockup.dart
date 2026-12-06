// A draft of the level-complete screen: the board gives way to the sky, where
// the level's star lights up.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/utils/persian_digits.dart';
import 'package:hadsoo/core/widgets/app_icons.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/stone_face.dart';

import 'constellation_painter.dart';
import 'desert_game_mockup.dart';
import 'game_parts.dart';
import 'mockup_ui.dart';

/// The constellation of levels 51 to 60.
const _pattern = [
  Offset(92, 478),
  Offset(124, 414),
  Offset(100, 346),
  Offset(168, 318),
  Offset(214, 376),
  Offset(272, 332),
  Offset(314, 388),
  Offset(300, 462),
  Offset(232, 494),
  Offset(170, 448),
];

/// Stars earned on levels 51 to 56.
const _before = [3, 2, 3, 2, 1, 3];

class WinMockup extends StatelessWidget {
  const WinMockup({
    super.key,
    required this.sky,
    required this.stars,
    required this.guesses,
    required this.coins,
  });

  final ui.Image sky;
  final int stars, guesses, coins;

  @override
  Widget build(BuildContext context) {
    final lit = [..._before, stars];
    final newest = _pattern[lit.length - 1];
    return SkyScreen(
      sky: sky,
      children: [
        Positioned.fill(child: CustomPaint(painter: _IgnitionPainter(lit))),
        Positioned(
          top: 34,
          left: 20,
          right: 20,
          child: GameBar(coins: 350 + coins),
        ),
        Positioned(
          top: 94,
          left: 20,
          right: 20,
          child: Text(
            Strings.solvedIn(stars, guesses),
            textAlign: TextAlign.center,
            style: mockupStyle(22, weight: FontWeight.w800),
          ),
        ),
        Positioned(
          top: 140,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 7,
            children: [
              for (final letter in draftAnswer.split(''))
                StoneFace(
                  width: 44,
                  height: 44,
                  radius: 9,
                  markSize: 8,
                  mineral: Mineral.of(LetterState.correct),
                  child: Text(
                    letter,
                    style: mockupStyle(20, weight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          top: 206,
          left: 0,
          right: 0,
          child: Semantics(
            label: Strings.maxStars(stars),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 18,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
                    child: SparkStar(lit: i < stars, size: i == 1 ? 46 : 34),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          left: newest.dx - 50,
          top: newest.dy - 46,
          width: 100,
          child: Text(
            'ستاره تازه',
            textAlign: TextAlign.center,
            style: mockupStyle(11, color: atlasGold, weight: FontWeight.w600),
          ),
        ),
        Positioned(
          top: 514,
          left: 20,
          right: 20,
          child: Text(
            '${lit.length.fa} از ${10.fa} ستاره این صورت فلکی روشن شد',
            textAlign: TextAlign.center,
            style: mockupStyle(12, color: inkText),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DuskSheet(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      Strings.reward,
                      style: mockupStyle(13, color: mutedText),
                    ),
                    Text(
                      '${coins.fa}+',
                      textDirection: TextDirection.rtl,
                      style: mockupStyle(
                        22,
                        color: atlasGold,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const BrassCoin(),
                  ],
                ),
                const Row(
                  spacing: 12,
                  children: [
                    Expanded(child: PaperButton(Strings.nextLevel)),
                    RoundIcon(AppIcons.share),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IgnitionPainter extends CustomPainter {
  const _IgnitionPainter(this.lit);

  /// Stars earned on each solved level; the last one has just lit up.
  final List<int> lit;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _pattern.length; i++) {
      final next = _pattern[(i + 1) % _pattern.length];
      if (i + 1 < lit.length) {
        ConstellationPainter.drawLink(
          canvas,
          _pattern[i],
          next,
          ConstellationPainter.strokePaint(atlasBlue.withValues(alpha: .7), .9),
        );
      } else {
        ConstellationPainter.drawDotted(canvas, _pattern[i], next, .5);
      }
    }
    for (var i = 0; i < _pattern.length; i++) {
      final at = _pattern[i];
      if (i >= lit.length) {
        canvas.drawCircle(
          at,
          5,
          ConstellationPainter.strokePaint(starWhite.withValues(alpha: .7), 1),
        );
        continue;
      }
      final earned = lit[i];
      final fresh = i == lit.length - 1;
      if (fresh) _flare(canvas, at);
      ConstellationPainter.drawStar(
        canvas,
        at,
        fresh ? 4.2 : 1.1 + earned * .75,
        fresh ? 38 : 5.0 + earned * 6,
        fresh ? atlasGold : atlasBlue,
        spikes: fresh || earned == 3,
      );
      for (var s = 0; s < earned; s++) {
        canvas.drawCircle(
          at + Offset((s - (earned - 1) / 2) * 6, 14),
          1.4,
          Paint()..color = atlasGold,
        );
      }
    }
  }

  /// The burst around a star that has just lit.
  void _flare(Canvas canvas, Offset at) {
    for (var k = 0; k < 12; k++) {
      final angle = k * math.pi / 6 + .26;
      final d = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        at + d * 18,
        at + d * (k.isEven ? 34 : 26),
        ConstellationPainter.strokePaint(atlasGold.withValues(alpha: .45), .8),
      );
    }
    canvas.drawCircle(
      at,
      24,
      ConstellationPainter.strokePaint(atlasGold.withValues(alpha: .28), .8),
    );
  }

  @override
  bool shouldRepaint(_IgnitionPainter old) => false;
}
