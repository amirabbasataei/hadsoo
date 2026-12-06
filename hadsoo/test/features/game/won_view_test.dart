import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/coin_badge.dart';
import 'package:hadsoo/core/widgets/paper_button.dart';
import 'package:hadsoo/data/words/level_config.dart';
import 'package:hadsoo/features/game/cubit/game_state.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';
import 'package:hadsoo/features/game/ui/stone_face.dart';
import 'package:hadsoo/features/game/ui/win_timeline.dart';
import 'package:hadsoo/features/game/ui/won_sky.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';
import 'package:hadsoo/features/levels/ui/constellation_painter.dart';

import '../../helpers/fonts.dart';
import '../../helpers/game_screen_pump.dart';

const _sizes = [Size(360, 640), Size(360, 800), Size(411, 914)];

/// An answer and a miss of the shortest and the longest word length, with the
/// first level of the band that uses them.
const _words = {'دست': ('کوه', 1), 'خانواده': ('دانشگاه', 243)};

void main() {
  final constellations = Constellations.fromJson(
    File('assets/config/constellations.json').readAsStringSync(),
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  GameState won(String answer, String miss, int level) {
    final guesses = [miss, miss, answer];
    final star = constellations.starOf(level);
    return GameState(
      status: GameStatus.won,
      level: level,
      answer: answer,
      maxGuesses: 6,
      guesses: guesses,
      marks: [for (final g in guesses) evaluateGuess(g, answer)],
      coins: 380,
      maxStars: 3,
      reward: const LevelReward(stars: 3, coins: 30),
      constellation: star.constellation,
      earned: List.filled(star.index + 1, 3),
    );
  }

  for (final size in _sizes) {
    for (final MapEntry(key: answer, value: (miss, level)) in _words.entries) {
      testWidgets('the win of a ${answer.length}-letter word fits '
          '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        // Overflows fail the test by themselves.
        await pumpGameScreen(tester, won(answer, miss, level), size: size);
        final screen = Offset.zero & size;
        void expectOnScreen(Rect r) {
          expect(r.left, greaterThanOrEqualTo(screen.left));
          expect(r.right, lessThanOrEqualTo(screen.right));
          expect(r.top, greaterThanOrEqualTo(screen.top));
          expect(r.bottom, lessThanOrEqualTo(screen.bottom));
        }

        final heading = tester.getRect(find.text(Strings.solvedIn(3, 3)));
        final tiles = find.descendant(
          of: find.byType(SolvedWord),
          matching: find.byType(StoneFace),
        );
        expect(tiles, findsNWidgets(answer.length));
        for (var i = 0; i < answer.length; i++) {
          final tile = tester.getRect(tiles.at(i));
          expectOnScreen(tile);
          expect(tile.width, closeTo(tile.height, .01));
          expect(tile.width, greaterThanOrEqualTo(30));
        }
        // Tiles fill from the right: the first letter is the rightmost.
        expect(
          tester.getCenter(tiles.first).dx,
          greaterThan(tester.getCenter(tiles.last).dx),
        );

        final earned = tester.getRect(find.byType(EarnedStars));
        final sky = tester.getRect(find.byType(WonSky));
        final canvas = tester.getRect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is ConstellationPainter,
          ),
        );
        final button = tester.getRect(find.byType(PaperButton));
        final badge = tester.getRect(find.byType(CoinBadge));
        expect(heading.bottom, lessThanOrEqualTo(tester.getRect(tiles.first).top));
        expect(tester.getRect(tiles.first).bottom, lessThanOrEqualTo(earned.top));
        expect(earned.bottom, lessThanOrEqualTo(sky.top));
        expect(sky.bottom, lessThanOrEqualTo(button.top));
        expect(badge.bottom, lessThanOrEqualTo(heading.top));
        // The constellation keeps room to be read on the smallest phone.
        expect(canvas.height, greaterThanOrEqualTo(180));
        expect(button.height, greaterThanOrEqualTo(48));
        for (final r in [heading, earned, sky, button, badge]) {
          expectOnScreen(r);
        }
      });
    }
  }

  testWidgets('next level works once the reward is shown, not before', (
    tester,
  ) async {
    var taps = 0;
    final state = won('دست', 'کوه', 1);
    await pumpGameScreen(tester, state, seconds: 1, onNext: () => taps++);
    await tester.tap(find.text(Strings.nextLevel), warnIfMissed: false);
    expect(taps, 0);

    await pumpGameScreen(tester, state, onNext: () => taps++);
    await tester.tap(find.text(Strings.nextLevel));
    expect(taps, 1);
    expect(WinTimeline.sheetDone, lessThan(WinTimeline.duration));
  });
}
