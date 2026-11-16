import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/game/data/letter_state.dart';

const _c = LetterState.correct;
const _p = LetterState.present;
const _a = LetterState.absent;

void main() {
  group('evaluateGuess', () {
    test('all correct for the answer itself', () {
      expect(evaluateGuess('ستاره', 'ستاره'), [_c, _c, _c, _c, _c]);
    });

    test('matches the three guesses shown in the design', () {
      expect(evaluateGuess('پرنده', 'ستاره'), [_a, _p, _a, _a, _c]);
      expect(evaluateGuess('مهتاب', 'ستاره'), [_a, _p, _p, _p, _a]);
      expect(evaluateGuess('ساحره', 'ستاره'), [_c, _p, _a, _c, _c]);
    });

    test(
      'a repeated guess letter is present only as often as the answer has it',
      () {
        // The answer has one ا: the second one in the guess is absent.
        expect(evaluateGuess('اااسس', 'ستاره'), [_a, _a, _c, _p, _a]);
      },
    );

    test('exact matches claim a letter before present ones do', () {
      // Answer has one ت (position 1). The guess's first ت must not steal it.
      expect(evaluateGuess('تتاره', 'ستاره'), [_a, _c, _c, _c, _c]);
    });

    test('a letter the answer has twice can be present twice', () {
      expect(evaluateGuess('ببدنه', 'دبدبه'), [_p, _c, _c, _a, _c]);
    });
  });
}
