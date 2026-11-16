enum LetterState { correct, present, absent }

/// Standard two-pass feedback: exact matches first, then each remaining answer
/// letter can be claimed by at most one "present" guess letter.
List<LetterState> evaluateGuess(String guess, String answer) {
  final result = List.filled(guess.length, LetterState.absent);
  final unclaimed = <String, int>{};
  for (var i = 0; i < guess.length; i++) {
    if (guess[i] == answer[i]) {
      result[i] = LetterState.correct;
    } else {
      unclaimed.update(answer[i], (n) => n + 1, ifAbsent: () => 1);
    }
  }
  for (var i = 0; i < guess.length; i++) {
    if (result[i] == LetterState.correct) continue;
    final left = unclaimed[guess[i]] ?? 0;
    if (left > 0) {
      result[i] = LetterState.present;
      unclaimed[guess[i]] = left - 1;
    }
  }
  return result;
}
