// Pieces of the game screen shared by the playing, win and loss drafts.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/app_icons.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';

import 'mockup_ui.dart';
import 'stone_tile.dart';

/// Best feedback per letter, for coloring the keyboard.
Map<String, LetterState> knownLetters(List<String> guesses, String answer) {
  final known = <String, LetterState>{};
  for (final guess in guesses) {
    final marks = evaluateGuess(guess, answer);
    for (var i = 0; i < guess.length; i++) {
      final old = known[guess[i]];
      if (old == null || marks[i].index < old.index) known[guess[i]] = marks[i];
    }
  }
  return known;
}

/// The sky behind a game screen.
class SkyScreen extends StatelessWidget {
  const SkyScreen({super.key, required this.sky, required this.children});

  final ui.Image sky;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: mockupStyle(14),
    child: Stack(
      children: [
        Positioned.fill(
          child: RawImage(
            image: sky,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
        ),
        ...children,
      ],
    ),
  );
}

class StoneBoard extends StatelessWidget {
  const StoneBoard({
    super.key,
    required this.answer,
    required this.guesses,
    this.typed,
    this.rows = 6,
  });

  final String answer;
  final List<String> guesses;

  /// Letters in the row being typed; null when no row is open.
  final String? typed;
  final int rows;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (var r = 0; r < rows; r++)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [for (var i = 0; i < answer.length; i++) _tile(r, i)],
        ),
    ],
  );

  Widget _tile(int row, int col) {
    if (row < guesses.length) {
      return StoneTile(
        letter: guesses[row][col],
        state: evaluateGuess(guesses[row], answer)[col],
      );
    }
    final open = typed;
    if (open == null || row > guesses.length) return const StoneTile();
    return StoneTile(
      letter: col < open.length ? open[col] : '',
      current: col == open.length,
    );
  }
}

class GameBar extends StatelessWidget {
  const GameBar({super.key, this.coins = 350});

  final int coins;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      const RoundIcon(AppIcons.back),
      Expanded(
        child: Text(
          Strings.level(57),
          style: mockupStyle(20, weight: FontWeight.w600),
        ),
      ),
      const RoundIcon(AppIcons.hint),
      const RoundIcon(AppIcons.settings),
      CoinBadge(coins),
    ],
  );
}

/// Guesses left on one side, the stars still reachable on the other.
class GameStatusRow extends StatelessWidget {
  const GameStatusRow({super.key, this.guessesLeft = 3, this.stars = 2});

  final int guessesLeft, stars;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        Strings.guessesLeft(guessesLeft),
        style: mockupStyle(12, color: mutedText),
      ),
      const Spacer(),
      Row(
        spacing: 6,
        children: [for (var i = 0; i < 3; i++) SparkStar(lit: i < stars)],
      ),
    ],
  );
}

class SparkStar extends StatelessWidget {
  const SparkStar({super.key, required this.lit, this.size = 14});

  final bool lit;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SparkPainter(lit));
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.lit);

  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 14);
    final path = Path()
      ..moveTo(7, 0)
      ..quadraticBezierTo(8, 6, 14, 7)
      ..quadraticBezierTo(8, 8, 7, 14)
      ..quadraticBezierTo(6, 8, 0, 7)
      ..quadraticBezierTo(6, 6, 7, 0);
    if (lit) {
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0x99E6C58A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(path, Paint()..color = const Color(0xFFF3DDAE));
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = mutedText,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.lit != lit;
}
