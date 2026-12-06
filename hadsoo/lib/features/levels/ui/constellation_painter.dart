import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/night_colors.dart';
import '../../../core/utils/svg_path.dart';
import '../../../core/widgets/star_canvas.dart';
import '../data/constellations.dart';
import 'figure_engraving.dart';

/// A constellation as a star atlas shows it. Solved stars are sized by the
/// stars earned, with one dot each; the next star has a reticle; the rest are
/// rings joined by dotted lines. Once every star is solved the figure appears.
class ConstellationPainter extends CustomPainter {
  const ConstellationPainter({
    required this.constellation,
    required this.earned,
    this.golden = false,
    this.ignition,
    this.tracing,
    this.revealFigure = true,
    this.scale,
  });

  /// The side of the square the sizes below were designed for.
  static const _designSide = 380.0;

  final Constellation constellation;

  /// Stars earned on each solved level, in the order they were played.
  final List<int> earned;
  final bool golden;

  /// Set while the star of the level just won lights up, from 0 (still the
  /// next star) to 1 (lit, with its link drawn). Null when no star is new.
  final double? ignition;

  /// Set while a finished constellation is traced for the player: from 0 (the
  /// stars alone) the links are drawn one after another, then the figure fades
  /// in, until 1. Null when it is shown as it is.
  final double? tracing;

  /// Whether a finished constellation shows its figure.
  final bool revealFigure;

  /// How large stars and strokes are; 1 is the size designed for a canvas 380
  /// wide. By default it follows the canvas, so a small copy of a constellation
  /// can pass a larger value to keep its stars readable.
  final double? scale;

  /// The square the constellation is laid out in: the largest one that fits.
  static Rect boxIn(Size size) {
    final side = math.min(size.width, size.height);
    return Rect.fromLTWH(
      (size.width - side) / 2,
      (size.height - side) / 2,
      side,
      side,
    );
  }

  /// Where star [index] is in a canvas of [size].
  static Offset starAt(Constellation constellation, int index, Size size) {
    final box = boxIn(size);
    final star = constellation.stars[index];
    return box.topLeft + Offset(star.dx * box.width, star.dy * box.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = boxIn(size);
    final scale = this.scale ?? box.width / _designSide;
    final tone = golden ? NightColors.brass : NightColors.starBlue;
    final stars = [
      for (var i = 0; i < constellation.stars.length; i++)
        starAt(constellation, i, size),
    ];
    final figure = constellation.figure;
    final traced = tracing;
    final figureAlpha = traced == null ? 1.0 : ((traced - .6) / .4).clamp(0, 1);
    if (figure != null &&
        revealFigure &&
        earned.length >= stars.length &&
        figureAlpha > 0) {
      if (figureAlpha < 1) {
        canvas.saveLayer(
          null,
          Paint()..color = Color.fromRGBO(0, 0, 0, figureAlpha.toDouble()),
        );
      }
      final w = box.width;
      final matrix = Matrix4(
        w,
        0,
        0,
        0,
        0,
        w,
        0,
        0,
        0,
        0,
        1,
        0,
        box.left,
        box.top,
        0,
        1,
      );
      paintEngraving(
        canvas,
        parseSvgPath(figure).transform(matrix.storage),
        tone,
        scale,
      );
      if (figureAlpha < 1) canvas.restore();
    }

    final progress = ignition;
    final fresh = progress == null ? -1 : earned.length - 1;
    final links = constellation.links;
    for (var k = 0; k < links.length; k++) {
      final (a, b) = links[k];
      if (traced != null) {
        // Drawn one after another over the first 60 % of the tracing.
        final grown = (traced / .6 * links.length - k).clamp(0, 1);
        if (grown > 0) {
          StarCanvas.link(
            canvas,
            stars[a],
            stars[b],
            StarCanvas.stroke(tone.withValues(alpha: .7), .9),
            gap: 10 * scale,
            grown: grown.toDouble(),
          );
        }
        continue;
      }
      if (math.max(a, b) >= earned.length) {
        StarCanvas.dotted(canvas, stars[a], stars[b], .55, scale: scale);
        continue;
      }
      final isNew = math.max(a, b) == fresh;
      // The link to the new star grows out of the older one.
      StarCanvas.link(
        canvas,
        stars[isNew ? math.min(a, b) : a],
        stars[isNew ? fresh : b],
        StarCanvas.stroke(tone.withValues(alpha: .7), .9),
        gap: 10 * scale,
        grown: isNew ? _linked(progress!) : 1,
      );
    }
    for (var i = 0; i < stars.length; i++) {
      if (i == fresh) {
        _fresh(canvas, stars[i], earned[i], scale, progress!);
      } else if (i < earned.length) {
        _solved(canvas, stars[i], earned[i], tone, scale);
      } else if (i == earned.length) {
        _next(canvas, stars[i], scale);
      } else {
        _locked(canvas, stars[i], scale);
      }
    }
  }

  /// The star lights during the first part of the ignition, the link draws
  /// during the rest.
  static double _lit(double ignition) =>
      Curves.easeOut.transform((ignition / .6).clamp(0, 1));

  static double _linked(double ignition) =>
      Curves.easeInOut.transform(((ignition - .4) / .6).clamp(0, 1));

  void _solved(Canvas canvas, Offset at, int n, Color tone, double scale) {
    StarCanvas.star(
      canvas,
      at,
      (1.1 + n * .75) * scale,
      (5.0 + n * 6) * scale,
      tone,
      spikes: n == 3,
    );
    _dots(canvas, at, n, scale);
  }

  /// One dot per star earned, so brightness is not the only cue.
  void _dots(Canvas canvas, Offset at, int n, double scale) {
    for (var s = 0; s < n; s++) {
      canvas.drawCircle(
        at + Offset((s - (n - 1) / 2) * 6, 14) * scale,
        1.4 * scale,
        Paint()..color = NightColors.brass,
      );
    }
  }

  /// The star of the level just won: the reticle gives way to a golden flare.
  void _fresh(Canvas canvas, Offset at, int n, double scale, double ignition) {
    final lit = _lit(ignition);
    if (lit < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - lit));
      _next(canvas, at, scale);
      canvas.restore();
    }
    if (lit == 0) return;
    for (var k = 0; k < 12; k++) {
      final angle = k * math.pi / 6 + .26;
      final d = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        at + d * 18 * scale * lit,
        at + d * (k.isEven ? 34 : 26) * scale * lit,
        StarCanvas.stroke(NightColors.brass.withValues(alpha: .45 * lit), .8),
      );
    }
    canvas.drawCircle(
      at,
      24 * scale * lit,
      StarCanvas.stroke(NightColors.brass.withValues(alpha: .28 * lit), .8),
    );
    StarCanvas.star(
      canvas,
      at,
      4.2 * scale * lit,
      38 * scale * lit,
      NightColors.brass,
      spikes: true,
    );
    _dots(canvas, at, n, scale);
  }

  void _next(Canvas canvas, Offset at, double scale) {
    StarCanvas.star(canvas, at, 2.6 * scale, 22 * scale, NightColors.brass);
    final reticle = StarCanvas.stroke(
      NightColors.brass.withValues(alpha: .9),
      1,
    );
    canvas.drawCircle(at, 13 * scale, reticle);
    for (var k = 0; k < 4; k++) {
      final d = Offset(math.cos(k * math.pi / 2), math.sin(k * math.pi / 2));
      canvas.drawLine(at + d * 17 * scale, at + d * 22 * scale, reticle);
    }
  }

  void _locked(Canvas canvas, Offset at, double scale) {
    canvas.drawCircle(
      at,
      5 * scale,
      StarCanvas.stroke(NightColors.starWhite.withValues(alpha: .75), 1),
    );
    canvas.drawCircle(
      at,
      1.1 * scale,
      Paint()..color = NightColors.starWhite.withValues(alpha: .7),
    );
  }

  @override
  bool shouldRepaint(ConstellationPainter old) =>
      old.constellation != constellation ||
      old.golden != golden ||
      old.ignition != ignition ||
      old.tracing != tracing ||
      old.revealFigure != revealFigure ||
      old.scale != scale ||
      !listEquals(old.earned, earned);
}
