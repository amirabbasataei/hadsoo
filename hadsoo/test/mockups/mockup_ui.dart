// Pieces of the natural style shared by the drafts.
import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/theme/app_text.dart';
import 'package:hadsoo/core/utils/persian_digits.dart';
import 'package:hadsoo/core/widgets/svg_icon.dart';

const inkText = Color(0xFFEDF1FA);
const mutedText = Color(0xFF93A0BA);
const hairline = Color(0x2EDCE6FF);
const paper = Color(0xFFE9E2D0);
const nightInk = Color(0xFF080D18);

TextStyle mockupStyle(
  double size, {
  Color color = inkText,
  FontWeight weight = FontWeight.w400,
  double height = 1.3,
}) => AppText.ui(size: size, color: color, weight: weight, height: height);

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {super.key});

  final SvgIconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0x66080D18),
      border: Border.all(color: hairline),
    ),
    child: SvgIcon(icon, size: 17, color: inkText, strokeWidth: 1.6),
  );
}

/// A plain struck coin in muted brass.
class BrassCoin extends StatelessWidget {
  const BrassCoin({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 15,
    height: 15,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF1DAA6), Color(0xFF9C7A3D)],
      ),
    ),
    child: Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x995E461C)),
      ),
    ),
  );
}

class CoinBadge extends StatelessWidget {
  const CoinBadge(this.coins, {super.key});

  final int coins;

  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: const Color(0x66080D18),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: hairline),
    ),
    child: Row(
      spacing: 8,
      children: [
        Text(coins.fa, style: mockupStyle(14, weight: FontWeight.w600)),
        const BrassCoin(),
      ],
    ),
  );
}

class PaperButton extends StatelessWidget {
  const PaperButton(this.text, {super.key, this.trailing});

  final String text;

  /// Shown after the text, such as a price.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: paper,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 14,
      children: [
        Text(
          text,
          style: mockupStyle(15, color: nightInk, weight: FontWeight.w800),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The smoked panel at the foot of the game screen.
class DuskSheet extends StatelessWidget {
  const DuskSheet({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: const BoxDecoration(
      color: Color(0xC7090B12),
      border: Border(top: BorderSide(color: hairline)),
    ),
    child: child,
  );
}
