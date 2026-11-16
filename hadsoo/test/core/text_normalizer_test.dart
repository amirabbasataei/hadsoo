import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/core/utils/persian_digits.dart';
import 'package:hadsoo/core/utils/text_normalizer.dart';

void main() {
  group('normalizeWord', () {
    test('turns Arabic ي and ك into Persian ی and ک', () {
      expect(normalizeWord('كتاب'), 'کتاب');
      expect(normalizeWord('بيمار'), 'بیمار');
    });

    test('removes tatweel and diacritics', () {
      expect(normalizeWord('سـتاره'), 'ستاره');
      expect(normalizeWord('سِتارَه'), 'ستاره');
    });

    test('folds آ, أ, إ, ؤ, ئ and ة onto keyboard letters', () {
      expect(normalizeWord('آبشار'), 'ابشار');
      expect(normalizeWord('مسئول'), 'مسیول');
      expect(normalizeWord('رحمة'), 'رحمه');
    });

    test('leaves ZWNJ in place so such words fail the keyboard check', () {
      final word = normalizeWord('می‌روم');
      expect(word.contains('‌'), isTrue);
      expect(isKeyboardWord(word), isFalse);
    });
  });

  group('isKeyboardWord', () {
    test('accepts words typed with the 32 keyboard letters', () {
      expect(isKeyboardWord('پرنده'), isTrue);
      expect(isKeyboardWord('چژگ'), isTrue);
    });

    test('rejects other characters', () {
      expect(isKeyboardWord('آب'), isFalse);
      expect(isKeyboardWord('abc'), isFalse);
      expect(isKeyboardWord('۱۲۳'), isFalse);
    });
  });

  test('numbers are written with Persian digits', () {
    expect(350.fa, '۳۵۰');
    expect(0.fa, '۰');
    expect(1234567890.fa, '۱۲۳۴۵۶۷۸۹۰');
  });
}
