import 'package:flutter/services.dart';

/// flutter_test draws every font as boxes unless the real ones are loaded.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }

  await load('Vazirmatn', [
    'Vazirmatn-Regular.ttf',
    'Vazirmatn-SemiBold.ttf',
    'Vazirmatn-Bold.ttf',
    'Vazirmatn-ExtraBold.ttf',
    'Vazirmatn-Black.ttf',
  ]);
  await load('Lalezar', ['Lalezar-Regular.ttf']);
}
