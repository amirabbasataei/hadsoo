import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/keycap.dart';
import '../../../core/widgets/svg_icon.dart';
import '../data/letter_state.dart';

const _keySoft = BoxShadow(
  color: Color.fromRGBO(10, 5, 40, .3),
  offset: Offset(0, 6),
  blurRadius: 8,
);
const _actionSoft = BoxShadow(
  color: AppColors.shadow,
  offset: Offset(0, 6),
  blurRadius: 10,
);

/// The Persian on-screen keyboard. Keys take the best feedback known for their
/// letter.
class GameKeyboard extends StatelessWidget {
  const GameKeyboard({
    super.key,
    required this.keyStates,
    required this.onLetter,
    required this.onDelete,
    required this.onSubmit,
  });

  final Map<String, LetterState> keyStates;
  final ValueChanged<String> onLetter;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final rows = Strings.keyboardRows;
    final bottom = math.max(30.0, MediaQuery.paddingOf(context).bottom);
    return CustomPaint(
      foregroundPainter: const InsetShadowPainter(
        radius: 28,
        offsetY: 1,
        blur: 0,
        color: Color.fromRGBO(255, 255, 255, .14),
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(6, 14, 6, bottom),
        decoration: const BoxDecoration(
          color: AppColors.keyboardTray,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            _row([for (final l in rows[0].split('')) _letterKey(l)]),
            _row([for (final l in rows[1].split('')) _letterKey(l)]),
            _row([
              _DeleteKey(onTap: onDelete),
              for (final l in rows[2].split('')) _letterKey(l),
              _SubmitKey(onTap: onSubmit),
            ]),
          ],
        ),
      ),
    );
  }

  /// Rows are always laid out left to right so the letters keep the same
  /// physical positions as a standard Persian keyboard, whatever the app's
  /// text direction.
  Widget _row(List<Widget> keys) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 4,
      children: keys,
    ),
  );

  Widget _letterKey(String letter) => _LetterKey(
    letter: letter,
    state: keyStates[letter],
    onTap: () => onLetter(letter),
  );
}

class _LetterKey extends StatelessWidget {
  const _LetterKey({
    required this.letter,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final LetterState? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, edge, ink, depth, soft) = switch (state) {
      LetterState.correct => (
        AppColors.mint,
        AppColors.mintEdge,
        AppColors.mintInk,
        4.0,
        _keySoft,
      ),
      LetterState.present => (
        AppColors.amber,
        AppColors.amberEdge,
        AppColors.amberInk,
        4.0,
        _keySoft,
      ),
      LetterState.absent => (
        AppColors.keyAbsent,
        AppColors.keyAbsentEdge,
        AppColors.keyAbsentInk,
        1.0,
        null,
      ),
      null => (
        AppColors.ivory,
        AppColors.ivoryEdge,
        AppColors.ink,
        4.0,
        _keySoft,
      ),
    };
    final mark = switch (state) {
      LetterState.correct => AppIcons.check,
      LetterState.present => AppIcons.ring,
      LetterState.absent => AppIcons.cross,
      null => null,
    };
    Widget key = Keycap(
      width: 29.5,
      height: 54,
      radius: 10,
      color: color,
      edge: edge,
      depth: depth,
      soft: soft,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Text(
              letter,
              style: AppText.ui(size: 18, weight: FontWeight.w800, color: ink),
            ),
          ),
          if (mark != null)
            PositionedDirectional(
              top: 3,
              start: 3,
              child: SvgIcon(mark, size: 8, color: ink, strokeWidth: 2.4),
            ),
        ],
      ),
    );
    if (state == LetterState.absent) {
      key = Transform.translate(offset: const Offset(0, 3), child: key);
    }
    return _Tappable(label: letter, onTap: onTap, child: key);
  }
}

class _SubmitKey extends StatelessWidget {
  const _SubmitKey({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Tappable(
    label: Strings.submit,
    onTap: onTap,
    child: Keycap(
      width: 46,
      height: 54,
      radius: 12,
      color: AppColors.coral,
      edge: AppColors.coralEdge,
      soft: _actionSoft,
      child: Text(
        Strings.submit,
        style: AppText.display(size: 21, color: const Color(0xFFFFFFFF)),
      ),
    ),
  );
}

class _DeleteKey extends StatelessWidget {
  const _DeleteKey({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Tappable(
    label: Strings.delete,
    onTap: onTap,
    child: Keycap(
      width: 46,
      height: 54,
      radius: 12,
      color: AppColors.ivory,
      edge: AppColors.ivoryEdge,
      soft: _actionSoft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          const SvgIcon(
            AppIcons.backspace,
            size: 20,
            color: AppColors.ink,
            strokeWidth: 2.2,
          ),
          Text(
            Strings.delete,
            style: AppText.ui(
              size: 11,
              weight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Tappable extends StatelessWidget {
  const _Tappable({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    ),
  );
}
