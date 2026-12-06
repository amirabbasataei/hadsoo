import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import '../../tool/sky/night_sky.dart';
import '../helpers/design_comparator.dart';

/// Phone pixels across; the renderer draws a 411 wide logical frame.
const _scale = 1080 / 411;

/// Compares like the design comparator, which allows for the JPEG loss, and on
/// `--update-goldens` writes the rendered sky as a JPEG.
class _SkyComparator extends DesignComparator {
  _SkyComparator() : super(Uri.parse('test/design_golden_test.dart'));

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {
    final target = File.fromUri(basedir.resolveUri(golden)).absolute;
    await target.parent.create(recursive: true);
    final temp = await Directory.systemTemp.createTemp('sky');
    try {
      final png = File('${temp.path}/sky.png');
      await png.writeAsBytes(imageBytes);
      final result = await Process.run('powershell', [
        '-NoProfile',
        '-File',
        'tool/sky/png_to_jpeg.ps1',
        png.path,
        target.path,
      ]);
      if (result.exitCode != 0) throw StateError('${result.stderr}');
    } finally {
      await temp.delete(recursive: true);
    }
  }
}

// The app shows these images instead of computing the skies on the phone. After
// changing anything in tool/sky/, run
// `flutter test --update-goldens test/sky/sky_assets_test.dart` (on Windows).
void main() {
  final skies = <Landscape, ui.Image>{};

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    goldenFileComparator = _SkyComparator();
    for (final landscape in Landscape.values) {
      skies[landscape] = await renderNightSky(
        landscape: landscape,
        scale: _scale,
      );
    }
  });

  for (final landscape in Landscape.values) {
    testWidgets('the ${landscape.name} sky image matches its renderer', (
      tester,
    ) async {
      await expectLater(
        skies[landscape],
        matchesGoldenFile('../assets/sky/${landscape.name}.jpg'),
      );
    });
  }
}
