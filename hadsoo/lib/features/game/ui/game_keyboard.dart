import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/dusk_sheet.dart';
import '../../../core/widgets/svg_icon.dart';
import '../../../core/widgets/tappable.dart';
import '../data/letter_state.dart';
import 'stone_face.dart';

const _keyHeight = 48.0;
const _keyWidth = 29.5;
const _actionWidth = 46.0;
const _gap = 4.0;
const _rowGap = 8.0;
const _padding = EdgeInsets.fromLTRB(6, 14, 6, 28);

/// Width of the longest row at full size, each key with its share of the gaps.
const _fullWidth = 12 * (_keyWidth + _gap);

/// The Persian on-screen keyboard. Keys take the best feedback known for their
/// letter, and get narrower on phones too small for the full width.
class GameKeyboard extends StatelessWidget {
  const GameKeyboard({
    super.key,
    required this.keyStates,
    required this.onLetter,
    required this.onDelete,
    required this.onSubmit,
  });

  /// Height of the three rows of keys, with their touch areas.
  static const keysHeight = 3 * (_keyHeight + _rowGap);

  /// The padding of the sheet around the keys. Panels that take the keyboard's
  /// place use it too, so the board above does not move.
  static EdgeInsets sheetPadding(BuildContext context) {
    final bottom = math.max(
      _padding.bottom,
      MediaQuery.paddingOf(context).bottom,
    );
    // Each key carries half of the surrounding gaps as part of its touch
    // area, so the sheet pads that much less.
    return EdgeInsets.fromLTRB(
      _padding.left - _gap / 2,
      _padding.top - _rowGap / 2,
      _padding.right - _gap / 2,
      bottom - _rowGap / 2,
    );
  }

  final Map<String, LetterState> keyStates;
  final ValueChanged<String> onLetter;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final rows = Strings.keyboardRows;
    return DuskSheet(
      padding: sheetPadding(context),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = math.min(1.0, box.maxWidth / _fullWidth);
          Widget letter(String l) => _LetterKey(
            letter: l,
            scale: scale,
            state: keyStates[l],
            onTap: () => onLetter(l),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _KeyRow([for (final l in rows[0].split('')) letter(l)]),
              _KeyRow([for (final l in rows[1].split('')) letter(l)]),
              _KeyRow([
                _Key(
                  label: Strings.delete,
                  onTap: onDelete,
                  width: _actionWidth,
                  scale: scale,
                  radius: 8,
                  fill: NightColors.deleteFill,
                  child: const SvgIcon(
                    AppIcons.backspace,
                    size: 20,
                    color: NightColors.ink,
                    strokeWidth: 1.8,
                  ),
                ),
                for (final l in rows[2].split('')) letter(l),
                _Key(
                  label: Strings.submit,
                  onTap: onSubmit,
                  width: _actionWidth,
                  scale: scale,
                  radius: 8,
                  fill: NightColors.paper,
                  child: Text(
                    Strings.submit,
                    style: AppText.night(
                      15,
                      color: NightColors.paperInk,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }
}

/// Rows are always laid out left to right so the letters keep the same physical
/// positions as a standard Persian keyboard, whatever the app's text direction.
class _KeyRow extends StatelessWidget {
  const _KeyRow(this.keys);

  final List<Widget> keys;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: keys),
  );
}

class _LetterKey extends StatelessWidget {
  const _LetterKey({
    required this.letter,
    required this.scale,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final double scale;
  final LetterState? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scored = state;
    return _Key(
      label: letter,
      onTap: onTap,
      width: _keyWidth,
      scale: scale,
      radius: 7,
      markSize: 7,
      mineral: scored == null ? null : Mineral.of(scored),
      fill: NightColors.keyFill,
      border: NightColors.keyBorder,
      child: Text(
        letter,
        style: AppText.night(
          17,
          weight: FontWeight.w600,
          color: scored == LetterState.absent
              ? NightColors.keyAbsentInk
              : NightColors.ink,
        ),
      ),
    );
  }
}

/// One key of [width] at full size, with its touch area reaching halfway to its
/// neighbours.
class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.onTap,
    required this.width,
    required this.scale,
    required this.radius,
    required this.fill,
    required this.child,
    this.border = NightColors.hairline,
    this.mineral,
    this.markSize = 9,
  });

  final String label;
  final VoidCallback onTap;
  final double width, scale, radius, markSize;
  final Color fill, border;
  final Mineral? mineral;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tappable(
    label: label,
    onTap: onTap,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _gap / 2 * scale,
        vertical: _rowGap / 2,
      ),
      child: StoneFace(
        width: width * scale,
        height: _keyHeight,
        radius: radius,
        markSize: markSize,
        mineral: mineral,
        fill: fill,
        border: border,
        child: child,
      ),
    ),
  );
}
