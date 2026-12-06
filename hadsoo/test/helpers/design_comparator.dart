import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compares a rendered screen with the image exported from the design.
/// Anti-aliasing differs a little between renderers, so a pixel only counts as
/// different when its color is clearly off, and a small share of different
/// pixels is allowed. Reference images are never rewritten by
/// `--update-goldens`. Every run leaves `<name>_actual.png` and `<name>_diff.png`
/// in `test/failures/` (git-ignored) for inspection.
class DesignComparator extends LocalFileComparator {
  DesignComparator(
    super.testFile, {
    this.maxDifferentShare = .015,
    this.channelTolerance = 48,
  });

  final double maxDifferentShare;
  final int channelTolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final expected = await getGoldenBytes(golden);
    final actualPixels = await _decode(imageBytes);
    final expectedPixels = await _decode(Uint8List.fromList(expected));
    if (actualPixels.width != expectedPixels.width ||
        actualPixels.height != expectedPixels.height) {
      throw FlutterError(
        'Size differs from the design: ${actualPixels.width}x${actualPixels.height}'
        ' vs ${expectedPixels.width}x${expectedPixels.height}',
      );
    }
    final diff = Uint8List(actualPixels.data.length);
    var different = 0;
    for (var i = 0; i < actualPixels.data.length; i += 4) {
      var worst = 0;
      for (var c = 0; c < 3; c++) {
        final d = (actualPixels.data[i + c] - expectedPixels.data[i + c]).abs();
        if (d > worst) worst = d;
      }
      final off = worst > channelTolerance;
      if (off) different++;
      diff[i] = off ? 255 : expectedPixels.data[i] ~/ 4;
      diff[i + 1] = off ? 0 : expectedPixels.data[i + 1] ~/ 4;
      diff[i + 2] = off ? 0 : expectedPixels.data[i + 2] ~/ 4;
      diff[i + 3] = 255;
    }
    final share = different / (actualPixels.width * actualPixels.height);
    final name = golden.pathSegments.last.split('.').first;
    final dir = Directory('${basedir.toFilePath()}failures')
      ..createSync(recursive: true);
    File('${dir.path}/${name}_actual.png').writeAsBytesSync(imageBytes);
    File('${dir.path}/${name}_diff.png').writeAsBytesSync(
      await _encode(diff, actualPixels.width, actualPixels.height),
    );
    if (share > maxDifferentShare) {
      throw FlutterError(
        '$name differs from the design in ${(share * 100).toStringAsFixed(2)} % of pixels '
        '(allowed ${(maxDifferentShare * 100).toStringAsFixed(2)} %).',
      );
    }
    // Keep the measured difference visible in the test output.
    // ignore: avoid_print
    print(
      '$name: ${(share * 100).toStringAsFixed(2)} % of pixels differ from the design',
    );
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}

  Future<({int width, int height, Uint8List data})> _decode(
    Uint8List bytes,
  ) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final data = (await image.toByteData())!;
    return (
      width: image.width,
      height: image.height,
      data: data.buffer.asUint8List(),
    );
  }

  Future<Uint8List> _encode(Uint8List rgba, int width, int height) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final image =
        (await (await descriptor.instantiateCodec()).getNextFrame()).image;
    return (await image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();
  }
}

/// For images generated from code: the same comparison, but `--update-goldens`
/// rewrites the file.
class AssetComparator extends DesignComparator {
  AssetComparator(super.testFile);

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {
    final file = File.fromUri(basedir.resolveUri(golden));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(imageBytes);
  }
}
