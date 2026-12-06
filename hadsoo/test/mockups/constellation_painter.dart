// Constellations of the map draft, drawn the way a star atlas shows them.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/utils/svg_path.dart';

import 'mockup_ui.dart';
import 'sky_map_mockup.dart';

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

  @override
  void paint(Canvas canvas, Size size) {
    StarCanvas.dotted(canvas, cypress[5], _hidden.last, .45);
    for (var i = 0; i < _hidden.length - 1; i++) {
      StarCanvas.link(
        canvas,
        _hidden[i],
        _hidden[i + 1],
        StarCanvas.stroke(atlasBlue.withValues(alpha: .3), .8),
      );
    }
    for (final p in _hidden) {
      StarCanvas.star(canvas, p, 1.8, 11, atlasBlue);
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
    StarCanvas.dotted(canvas, _pomegranate[5], cypress.first, .4);
    final fruit = parseSvgPath(
      'M71 590C42 590 34 612 36 634C39 655 55 663 70 663C91 663 105 647 104 626'
      'C104 603 89 590 81 592L87 569L77 578L71 566L67 579L57 572L63 590Z',
    );
    canvas.drawPath(fruit, StarCanvas.stroke(const Color(0x55D9A3A0), .8));
    for (var i = 0; i < _pomegranate.length; i++) {
      final next = _pomegranate[(i + 1) % _pomegranate.length];
      StarCanvas.link(
        canvas,
        _pomegranate[i],
        next,
        StarCanvas.stroke(const Color(0x66EAF0FF), .8),
      );
    }
    for (var i = 0; i < _pomegranate.length; i++) {
      StarCanvas.star(
        canvas,
        _pomegranate[i],
        i.isEven ? 1.9 : 1.4,
        9,
        atlasBlue,
      );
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
        StarCanvas.stroke(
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
      canvas.drawPath(path, StarCanvas.stroke(_tone.withValues(alpha: .7), 1));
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
        StarCanvas.link(
          canvas,
          cypress[a],
          cypress[b],
          StarCanvas.stroke(_tone.withValues(alpha: .7), .9),
        );
      } else {
        StarCanvas.dotted(canvas, cypress[a], cypress[b], .55);
      }
    }
    for (var i = 0; i < cypress.length; i++) {
      final at = cypress[i];
      if (i < solved) {
        final n = earned[i];
        StarCanvas.star(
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
        StarCanvas.star(canvas, at, 2.6, 22, atlasGold);
        final reticle = StarCanvas.stroke(atlasGold.withValues(alpha: .9), 1);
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
          StarCanvas.stroke(starWhite.withValues(alpha: .75), 1),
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
