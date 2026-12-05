// Constellations of the map draft, drawn the way a star atlas shows them.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/utils/svg_path.dart';

import 'sky_map_mockup.dart';

const starWhite = Color(0xFFEAF0FF);
const atlasBlue = Color(0xFFA9C4E8);
const atlasGold = Color(0xFFE6C58A);

/// The cypress, levels 11 to 20, in the order they are played. Slightly uneven,
/// as real star patterns are.
const cypress = [
  Offset(212, 624),
  Offset(186, 562),
  Offset(163, 531),
  Offset(153, 461),
  Offset(180, 381),
  Offset(232, 272),
  Offset(245, 362),
  Offset(270, 440),
  Offset(260, 529),
  Offset(241, 559),
];

const _pomegranate = [
  Offset(71, 590),
  Offset(43, 607),
  Offset(36, 638),
  Offset(64, 661),
  Offset(95, 649),
  Offset(104, 614),
  Offset(81, 592),
  Offset(77, 570),
];

const _hidden = [
  Offset(90, 254),
  Offset(113, 213),
  Offset(160, 196),
  Offset(148, 242),
  Offset(189, 266),
];

class ConstellationPainter extends CustomPainter {
  const ConstellationPainter(this.moment, this.earned);

  final SkyMapMoment moment;

  /// Stars earned on each solved level.
  final List<int> earned;

  bool get _playing => moment == SkyMapMoment.playing;
  Color get _tone => moment == SkyMapMoment.golden ? atlasGold : atlasBlue;

  static Paint strokePaint(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width
    ..color = color;

  /// A line between two stars that stops short of both.
  static void drawLink(Canvas canvas, Offset a, Offset b, Paint paint) {
    final step = (b - a) / (b - a).distance;
    canvas.drawLine(a + step * 10, b - step * 10, paint);
  }

  static void drawDotted(Canvas canvas, Offset a, Offset b, double alpha) {
    final length = (b - a).distance;
    final step = (b - a) / length;
    final paint = Paint()..color = atlasBlue.withValues(alpha: alpha);
    for (var d = 10.0; d < length - 8; d += 6) {
      canvas.drawCircle(a + step * d, .85, paint);
    }
  }

  /// A point of light: halo, core and, for the brightest, diffraction spikes.
  static void drawStar(
    Canvas canvas,
    Offset at,
    double core,
    double halo,
    Color tint, {
    bool spikes = false,
  }) {
    canvas.drawCircle(
      at,
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tint.withValues(alpha: .55),
            tint.withValues(alpha: .13),
            tint.withValues(alpha: 0),
          ],
          stops: const [0, .35, 1],
        ).createShader(Rect.fromCircle(center: at, radius: halo)),
    );
    if (spikes) {
      for (final d in const [Offset(1, 0), Offset(0, 1)]) {
        final from = at - d * halo * 1.15, to = at + d * halo * 1.15;
        canvas.drawLine(
          from,
          to,
          strokePaint(starWhite, .7)
            ..shader = LinearGradient(
              begin: d.dx == 1 ? Alignment.centerLeft : Alignment.topCenter,
              end: d.dx == 1 ? Alignment.centerRight : Alignment.bottomCenter,
              colors: [
                tint.withValues(alpha: 0),
                tint.withValues(alpha: .85),
                tint.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromPoints(from, to).inflate(.5)),
        );
      }
    }
    canvas.drawCircle(
      at,
      core,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .5),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    drawDotted(canvas, cypress[5], _hidden.last, .45);
    for (var i = 0; i < _hidden.length - 1; i++) {
      drawLink(
        canvas,
        _hidden[i],
        _hidden[i + 1],
        strokePaint(atlasBlue.withValues(alpha: .3), .8),
      );
    }
    for (final p in _hidden) {
      drawStar(canvas, p, 1.8, 11, atlasBlue);
    }

    if (_playing) {
      _finished(canvas);
    } else {
      _figure(canvas);
    }
    _cypressStars(canvas);
  }

  /// The pomegranate, already complete, and the way on from it.
  void _finished(Canvas canvas) {
    drawDotted(canvas, _pomegranate[5], cypress.first, .4);
    final fruit = parseSvgPath(
      'M71 590C42 590 34 612 36 634C39 655 55 663 70 663C91 663 105 647 104 626'
      'C104 603 89 590 81 592L87 569L77 578L71 566L67 579L57 572L63 590Z',
    );
    canvas.drawPath(fruit, strokePaint(const Color(0x55D9A3A0), .8));
    for (var i = 0; i < _pomegranate.length; i++) {
      final next = _pomegranate[(i + 1) % _pomegranate.length];
      drawLink(
        canvas,
        _pomegranate[i],
        next,
        strokePaint(const Color(0x66EAF0FF), .8),
      );
    }
    for (var i = 0; i < _pomegranate.length; i++) {
      drawStar(canvas, _pomegranate[i], i.isEven ? 1.9 : 1.4, 9, atlasBlue);
    }
  }

  /// The revealed cypress: a faint engraving made of haze, fine strokes and
  /// star dust behind its stars.
  void _figure(Canvas canvas) {
    final crown = parseSvgPath(
      'M213 571C190 573 166 557 157 522C147 487 150 444 164 408'
      'C181 362 215 326 232 272C231 312 246 335 256 363C270 397 277 428 272 463'
      'C273 509 262 546 240 562C232 569 222 571 213 571Z',
    );
    final trunk = parseSvgPath(
      'M209 570C211 590 209 608 203 626L222 626C217 608 217 590 219 570Z',
    );
    canvas.drawPath(
      crown,
      Paint()
        ..color = _tone.withValues(alpha: .2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    final random = math.Random(3);
    final bounds = crown.getBounds();
    canvas
      ..save()
      ..clipPath(crown);
    var leaves = 0;
    while (leaves < 760) {
      final p = Offset(
        bounds.left + random.nextDouble() * bounds.width,
        bounds.top + random.nextDouble() * bounds.height,
      );
      if (!crown.contains(p)) continue;
      leaves++;
      final lean = (p.dx - 214) * .11 + (random.nextDouble() - .5) * 5;
      final length = 7 + random.nextDouble() * 11;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy)
          ..quadraticBezierTo(
            p.dx + lean,
            p.dy - length * .45,
            p.dx + lean * .55,
            p.dy - length,
          ),
        strokePaint(
          _tone.withValues(alpha: .16 + random.nextDouble() * .34),
          .8,
        ),
      );
      canvas.drawCircle(
        p,
        random.nextDouble() * .7,
        Paint()..color = starWhite.withValues(alpha: random.nextDouble() * .5),
      );
    }
    canvas.restore();
    for (final path in [crown, trunk]) {
      canvas.drawPath(path, strokePaint(_tone.withValues(alpha: .7), 1));
    }
  }

  void _cypressStars(Canvas canvas) {
    final solved = earned.length;
    final links = [
      for (var i = 0; i < cypress.length - 1; i++) (i, i + 1),
      (9, 1),
    ];
    for (final (a, b) in links) {
      if (a < solved && b < solved) {
        drawLink(
          canvas,
          cypress[a],
          cypress[b],
          strokePaint(_tone.withValues(alpha: .7), .9),
        );
      } else {
        drawDotted(canvas, cypress[a], cypress[b], .55);
      }
    }
    for (var i = 0; i < cypress.length; i++) {
      final at = cypress[i];
      if (i < solved) {
        final n = earned[i];
        drawStar(
          canvas,
          at,
          1.1 + n * .75,
          5.0 + n * 6,
          moment == SkyMapMoment.golden ? atlasGold : atlasBlue,
          spikes: n == 3,
        );
        // One tick per star earned, so brightness is not the only cue.
        for (var s = 0; s < n; s++) {
          canvas.drawCircle(
            at + Offset((s - (n - 1) / 2) * 6, 14),
            1.4,
            Paint()..color = atlasGold,
          );
        }
      } else if (_playing && i == solved) {
        drawStar(canvas, at, 2.6, 22, atlasGold);
        final reticle = strokePaint(atlasGold.withValues(alpha: .9), 1);
        canvas.drawCircle(at, 13, reticle);
        for (var k = 0; k < 4; k++) {
          final d = Offset(
            math.cos(k * math.pi / 2),
            math.sin(k * math.pi / 2),
          );
          canvas.drawLine(at + d * 17, at + d * 22, reticle);
        }
        canvas.drawLine(
          at + const Offset(24, 0),
          at + const Offset(40, 0),
          reticle,
        );
      } else {
        canvas.drawCircle(
          at,
          5,
          strokePaint(starWhite.withValues(alpha: .75), 1),
        );
        canvas.drawCircle(
          at,
          1.1,
          Paint()..color = starWhite.withValues(alpha: .7),
        );
      }
    }
  }

  @override
  bool shouldRepaint(ConstellationPainter old) => false;
}
