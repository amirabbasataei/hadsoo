import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/keycap.dart';
import '../../../core/widgets/svg_icon.dart';
import '../data/letter_state.dart';

enum TileKind { empty, active, typed, hint, correct, present, absent }

const _soft = BoxShadow(
  color: Color.fromRGBO(10, 5, 40, .3),
  offset: Offset(0, 8),
  blurRadius: 12,
);

class _Look {
  const _Look(
    this.color,
    this.edge,
    this.ink,
    this.depth,
    this.soft,
    this.highlight, {
    this.dy = 0,
  });

  final Color color;
  final Color edge;
  final Color ink;
  final double depth;
  final BoxShadow? soft;
  final Color? highlight;
  final double dy;
}

const _looks = {
  TileKind.correct: _Look(
    AppColors.mint,
    AppColors.mintEdge,
    AppColors.mintInk,
    5,
    _soft,
    Color.fromRGBO(255, 255, 255, .45),
  ),
  TileKind.present: _Look(
    AppColors.amber,
    AppColors.amberEdge,
    AppColors.amberInk,
    5,
    _soft,
    Color.fromRGBO(255, 255, 255, .55),
  ),
  TileKind.absent: _Look(
    AppColors.absent,
    AppColors.absentEdge,
    AppColors.absentInk,
    2,
    BoxShadow(
      color: Color.fromRGBO(10, 5, 40, .25),
      offset: Offset(0, 3),
      blurRadius: 6,
    ),
    null,
    dy: 3,
  ),
  TileKind.hint: _Look(
    AppColors.hint,
    AppColors.hintEdge,
    AppColors.hintInk,
    5,
    _soft,
    Color.fromRGBO(255, 255, 255, .6),
  ),
  TileKind.typed: _Look(
    AppColors.ivory,
    AppColors.ivoryEdge,
    AppColors.ink,
    5,
    _soft,
    Color.fromRGBO(255, 255, 255, .8),
  ),
};

TileKind tileKindOf(LetterState state) => switch (state) {
  LetterState.correct => TileKind.correct,
  LetterState.present => TileKind.present,
  LetterState.absent => TileKind.absent,
};

/// One 60x60 tile of the board.
class LetterTile extends StatelessWidget {
  const LetterTile({
    super.key,
    required this.kind,
    this.letter = '',
    this.raised = false,
    this.soft,
    this.showHighlight = true,
    this.markOpacity = 1,
  });

  final TileKind kind;
  final String letter;

  /// The letter that was just typed lifts and grows a little.
  final bool raised;

  /// Replaces the soft drop shadow (the winning row glows).
  final BoxShadow? soft;
  final bool showHighlight;
  final double markOpacity;

  @override
  Widget build(BuildContext context) {
    final look = _looks[kind];
    if (look == null) return _Socket(active: kind == TileKind.active);

    final mark = switch (kind) {
      TileKind.correct => (AppIcons.check, 2.0, Strings.letterCorrect),
      TileKind.present => (AppIcons.ring, 2.0, Strings.letterPresent),
      TileKind.absent => (AppIcons.cross, 1.8, Strings.letterAbsent),
      TileKind.hint => (AppIcons.hint, 2.0, Strings.letterHint),
      _ => null,
    };
    Widget tile = Semantics(
      label: mark == null ? letter : '$letter، ${mark.$3}',
      excludeSemantics: true,
      child: Keycap(
        width: 60,
        height: 60,
        radius: 14,
        color: look.color,
        edge: look.edge,
        depth: look.depth,
        soft: soft ?? look.soft,
        highlight: showHighlight ? look.highlight : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Text(
                letter,
                style: AppText.ui(
                  size: 32,
                  weight: FontWeight.w800,
                  color: look.ink,
                ),
              ),
            ),
            if (mark != null)
              PositionedDirectional(
                top: 5,
                start: 6,
                child: Opacity(
                  opacity: markOpacity,
                  child: SvgIcon(
                    mark.$1,
                    size: 12,
                    color: look.ink,
                    strokeWidth: mark.$2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (raised) {
      tile = Transform.translate(
        offset: const Offset(0, -2),
        child: Transform.scale(scale: 1.05, child: tile),
      );
    } else if (look.dy != 0) {
      tile = Transform.translate(offset: Offset(0, look.dy), child: tile);
    }
    return tile;
  }
}

/// Empty sunken slot; the one being typed into gets a gold outline.
class _Socket extends StatelessWidget {
  const _Socket({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final border = active ? 2.0 : 1.5;
    return CustomPaint(
      foregroundPainter: _SocketPainter(active: active, border: border),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.socketFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.gold : AppColors.socketBorder,
            width: border,
          ),
        ),
      ),
    );
  }
}

class _SocketPainter extends CustomPainter {
  const _SocketPainter({required this.active, required this.border});

  final bool active;
  final double border;

  @override
  void paint(Canvas canvas, Size size) {
    InsetShadowPainter(
      radius: 14,
      offsetY: 3,
      blur: 6,
      color: const Color.fromRGBO(0, 0, 0, .3),
      inset: border,
    ).paint(canvas, size);
    if (active) {
      final box = RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(14),
      );
      canvas.drawDRRect(
        box.inflate(3),
        box,
        Paint()..color = const Color.fromRGBO(255, 211, 107, .2),
      );
    }
  }

  @override
  bool shouldRepaint(_SocketPainter old) =>
      old.active != active || old.border != border;
}
