const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

extension PersianDigits on int {
  /// The number written with Persian digits, e.g. 12 -> ۱۲.
  String get fa => toString().replaceAllMapped(
    RegExp('[0-9]'),
    (m) => _persianDigits[int.parse(m[0]!)],
  );
}
