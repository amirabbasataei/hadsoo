// A visual draft of the game screen in the natural style, for review only.
// Nothing here is part of the app.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:hadsoo/features/game/ui/game_keyboard.dart';

import 'game_parts.dart';

const draftAnswer = 'ستاره';
const _guesses = ['پرنده', 'مهتاب', 'ساحره'];

class DesertGameMockup extends StatelessWidget {
  const DesertGameMockup({super.key, required this.sky});

  final ui.Image sky;

  @override
  Widget build(BuildContext context) => SkyScreen(
    sky: sky,
    children: [
      const Positioned(top: 34, left: 20, right: 20, child: GameBar()),
      const Positioned(top: 94, left: 52, right: 52, child: GameStatusRow()),
      const Positioned(
        top: 142,
        left: 0,
        right: 0,
        child: StoneBoard(answer: draftAnswer, guesses: _guesses, typed: 'ستا'),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: GameKeyboard(
          keyStates: knownLetters(_guesses, draftAnswer),
          onLetter: (_) {},
          onDelete: () {},
          onSubmit: () {},
        ),
      ),
    ],
  );
}
