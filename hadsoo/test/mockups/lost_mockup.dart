// A draft of running out of guesses: the answer stays hidden and a panel takes
// the keyboard's place.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/core/strings.dart';
import 'package:hadsoo/core/utils/persian_digits.dart';

import 'desert_game_mockup.dart';
import 'game_parts.dart';
import 'mockup_ui.dart';

const _misses = ['پرنده', 'مهتاب', 'ساحره', 'سفارش', 'سرباز', 'ستایش'];
const _cost = 20;

enum LostMoment { canBuy, noCoins, afterExtra }

class LostMockup extends StatelessWidget {
  const LostMockup(this.moment, {super.key, required this.sky});

  final LostMoment moment;
  final ui.Image sky;

  @override
  Widget build(BuildContext context) {
    final extraUsed = moment == LostMoment.afterExtra;
    final broke = moment == LostMoment.noCoins;
    return SkyScreen(
      sky: sky,
      children: [
        Positioned(
          top: 34,
          left: 20,
          right: 20,
          child: GameBar(coins: broke ? 5 : (extraUsed ? 330 : 350)),
        ),
        Positioned(
          top: broke ? 88 : 94,
          left: 52,
          right: 52,
          child: broke
              ? const _Notice()
              : const GameStatusRow(guessesLeft: 0, stars: 0),
        ),
        Positioned(
          top: 142,
          left: 0,
          right: 0,
          child: StoneBoard(
            answer: draftAnswer,
            guesses: [..._misses, if (extraUsed) 'پرنده'],
            rows: extraUsed ? 7 : 6,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DuskSheet(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Column(
                  spacing: 4,
                  children: [
                    Text(
                      Strings.outOfGuesses,
                      style: mockupStyle(21, weight: FontWeight.w800),
                    ),
                    Text(
                      Strings.answerStillHidden,
                      style: mockupStyle(12, color: mutedText),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
                if (extraUsed)
                  const PaperButton(Strings.restart)
                else ...[
                  Opacity(
                    opacity: broke ? .4 : 1,
                    child: PaperButton(
                      Strings.extraGuess,
                      trailing: Row(
                        spacing: 6,
                        children: [
                          Text(
                            _cost.fa,
                            style: mockupStyle(
                              15,
                              color: nightInk,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const BrassCoin(),
                        ],
                      ),
                    ),
                  ),
                  const _QuietButton(Strings.restart),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xE6090B12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x99E0806F)),
      ),
      child: Text(
        Strings.notEnoughCoinsForExtraGuess(_cost),
        style: mockupStyle(13, weight: FontWeight.w600),
      ),
    ),
  );
}

class _QuietButton extends StatelessWidget {
  const _QuietButton(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    height: 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0x14DCE6FF),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0x55DCE6FF)),
    ),
    child: Text(text, style: mockupStyle(15, weight: FontWeight.w600)),
  );
}
