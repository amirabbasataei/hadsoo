import 'utils/persian_digits.dart';

/// All user-visible Persian text lives here.
abstract final class Strings {
  static const appName = 'ستاره';

  static const back = 'بازگشت';
  static const hint = 'راهنما';

  static const submit = 'ثبت';
  static const delete = 'حذف';

  static const notEnoughLetters = 'حروف کافی نیست';
  static const notInWordList = 'این کلمه در فهرست نیست';
  static const noMoreHints = 'راهنمای بیشتری نمانده';
  static const showCategory = 'نمایش دسته';

  static const letterCorrect = 'در جای درست';
  static const letterPresent = 'در جای نادرست';
  static const letterAbsent = 'در کلمه نیست';
  static const letterHint = 'راهنما';

  static const outOfGuesses = 'حدس‌ها تمام شد!';
  static const answerStillHidden = 'کلمه هنوز مخفی است';
  static const extraGuess = 'یک حدس اضافه';
  static const restart = 'شروع دوباره';

  static const reward = 'جایزه';
  static const nextLevel = 'مرحله بعد';
  static const newStar = 'ستاره تازه';

  static const seeConstellation = 'ببین صورت فلکی';
  static const continueJourney = 'ادامه سفر';
  static const goldenMark = 'نشان طلایی';
  static const skyMap = 'نقشه آسمان';
  static const album = 'آلبوم آسمان';
  static const hidden = '؟؟؟';
  static const unknownConstellation = 'صورت فلکی ناشناخته';
  static const unknown = 'ناشناخته';
  static const skyFinished = 'همه ستاره‌های آسمان روشن شدند';

  static const splashTagline = 'کلمه را حدس بزن، ستاره جمع کن';
  static const splashLoading = 'در حال آماده‌سازی کلمه‌ها…';
  static const splashLoadingLabel = 'در حال آماده‌سازی';
  static const splashVersion = 'نسخه ۱٫۰';

  /// The word the splash loader spells out, one tile per letter.
  static const splashWord = 'روشنی';

  /// Standard Persian keyboard, rows listed from the left-hand key.
  static const keyboardRows = ['ضصثقفغعهخحجچ', 'شسیبلاتنمکگ', 'ظطزرذدپوژ'];

  static String percent(int n) => '${n.fa}٪';
  static String level(int n) => 'مرحله ${n.fa}';
  static String category(String label) => 'دسته: $label';
  static String unnamedConstellation(int n) => 'صورت فلکی ${n.fa}';
  static String guessesLeft(int n) => '${n.fa} حدس مانده';
  static String maxStars(int n) => 'حداکثر ${n.fa} ستاره ممکن';
  static String guessesUsed(int used, int max) => '${used.fa} از ${max.fa} حدس';
  static String coins(int n) => 'سکه: ${n.fa}';
  static String score(int stars, int total) => 'امتیاز ${stars.fa} از ${total.fa}';
  static String prize(int coins) => 'پاداش ${coins.fa}';
  static String ofTotal(int n, int total) => '${n.fa} از ${total.fa}';
  static String continueLevel(int n) => 'ادامه مرحله ${n.fa}';
  static String constellationInSky(String sky, int n, int total) =>
      'آسمان $sky  ·  صورت فلکی ${n.fa} از ${total.fa}';
  static String earnedStars(int n) => '${n.fa} ستاره به دست آمد';
  static String starsLit(int lit, int total) =>
      '${lit.fa} از ${total.fa} ستاره این صورت فلکی روشن شد';
  static String notEnoughCoins(int cost) =>
      'برای راهنما ${cost.fa} سکه لازم است';
  static String extraGuessFor(int cost) => '$extraGuess، ${cost.fa} سکه';
  static String notEnoughCoinsForExtraGuess(int cost) =>
      'برای حدس اضافه ${cost.fa} سکه لازم است';
  static String solvedIn(int stars, int guesses) =>
      '${_praise[stars - 1]} در ${guesses.fa} حدس';

  static const _praise = ['آفرین!', 'خیلی خوب!', 'عالی!'];
}
