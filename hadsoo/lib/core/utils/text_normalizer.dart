import '../strings.dart';

/// The 32 letters that exist on the on-screen keyboard.
final Set<String> keyboardLetters = Strings.keyboardRows
    .join()
    .split('')
    .toSet();

const _letterMap = {
  'ي': 'ی',
  'ى': 'ی',
  'ك': 'ک',
  // The keyboard has no آ / ئ / ء / ة forms, so they fold onto base letters.
  'آ': 'ا',
  'أ': 'ا',
  'إ': 'ا',
  'ٱ': 'ا',
  'ؤ': 'و',
  'ئ': 'ی',
  'ة': 'ه',
};

final _tatweelAndDiacritics = RegExp('[ـً-ْٰ]');

/// Normalizes a word the same way for word lists and for player input:
/// Arabic ي/ك become Persian ی/ک, tatweel and harakat are removed and the
/// آ/أ/إ/ؤ/ئ/ة forms fold onto ا/و/ی/ه. ZWNJ is left untouched, so a word
/// containing it fails [isKeyboardWord] and is excluded from the word lists.
String normalizeWord(String word) {
  final cleaned = word.replaceAll(_tatweelAndDiacritics, '');
  return cleaned.split('').map((c) => _letterMap[c] ?? c).join();
}

/// True when every letter can be typed on the on-screen keyboard.
bool isKeyboardWord(String word) =>
    word.split('').every(keyboardLetters.contains);
