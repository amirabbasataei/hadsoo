// The keyboard of the natural style, over the dunes.
import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/widgets/app_icons.dart';
import 'package:hadsoo/core/widgets/svg_icon.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';

import 'mockup_ui.dart';
import 'stone_tile.dart';

class DesertKeyboard extends StatelessWidget {
  const DesertKeyboard({super.key, required this.known});

  final Map<String, LetterState> known;

  @override
  Widget build(BuildContext context) {
    final rows = Strings.keyboardRows;
    return DuskSheet(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          _row([for (final l in rows[0].split('')) _key(l)]),
          _row([for (final l in rows[1].split('')) _key(l)]),
          _row([
            const _Action(
              fill: Color(0x1FDCE6FF),
              child: SvgIcon(
                AppIcons.backspace,
                size: 20,
                color: inkText,
                strokeWidth: 1.8,
              ),
            ),
            for (final l in rows[2].split('')) _key(l),
            _Action(
              fill: paper,
              child: Text(
                Strings.submit,
                style: mockupStyle(
                  15,
                  color: nightInk,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  /// Left to right, so letters keep their places on a Persian keyboard.
  Widget _row(List<Widget> keys) => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 4,
      children: keys,
    ),
  );

  Widget _key(String letter) {
    final state = known[letter];
    return StoneFace(
      width: 29.5,
      height: 48,
      radius: 7,
      markSize: 7,
      state: state,
      fill: const Color(0x2BDCE6FF),
      border: const Color(0x1FDCE6FF),
      child: Text(
        letter,
        style: mockupStyle(
          17,
          weight: FontWeight.w600,
          color: state == LetterState.absent
              ? const Color(0xFF6C768D)
              : inkText,
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.fill, required this.child});

  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      StoneFace(width: 46, height: 48, radius: 8, fill: fill, child: child);
}
