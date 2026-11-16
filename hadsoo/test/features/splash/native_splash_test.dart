import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/splash/ui/splash_screen.dart';

import '../../helpers/design_comparator.dart';
import '../../helpers/design_harness.dart';
import '../../helpers/fonts.dart';

/// Same as the design comparator, but `--update-goldens` rewrites the image.
class _NativeSplashComparator extends DesignComparator {
  _NativeSplashComparator() : super(Uri.parse('test/design_golden_test.dart'));

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {
    await File.fromUri(basedir.resolveUri(golden)).writeAsBytes(imageBytes);
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    goldenFileComparator = _NativeSplashComparator();
  });

  // flutter_native_splash shows assets/splash/background.png until Flutter
  // draws its first frame, so that image must be the splash at 0 s. Run
  // `flutter test --update-goldens test/features/splash/native_splash_test.dart`
  // and then `dart run flutter_native_splash:create` after changing the splash.
  designTest('the native splash image is the first frame of the splash', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 1080 / 411;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData.fromView(tester.view),
          child: const SplashScreen(clock: AlwaysStoppedAnimation(0)),
        ),
      ),
    );
    await expectLater(
      find.byType(SplashScreen),
      matchesGoldenFile('../assets/splash/background.png'),
    );
  });
}
