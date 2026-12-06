import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadsoo/features/levels/data/constellations.dart';
import 'package:hadsoo/features/levels/ui/constellation_painter.dart';

import '../../helpers/design_harness.dart';

const _side = 380.0;

/// Stars earned on each level: a constellation under way, finished, and
/// finished with a golden mark.
const _states = [
  (earned: [3, 2, 3, 1, 3, 2], golden: false),
  (earned: [3, 2, 3, 1, 3, 2, 2, 3, 2, 2], golden: false),
  (earned: [3, 3, 2, 3, 3, 3, 2, 3, 3, 3], golden: true),
];

void main() {
  late ui.Image sky;
  final constellations = Constellations.fromJson(
    File('assets/config/constellations.json').readAsStringSync(),
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    sky = await decodeImageFromList(
      File('assets/sky/mountains.jpg').readAsBytesSync(),
    );
  });

  // Each file shows the same constellation under way, finished and golden.
  for (final c in constellations.all.take(5)) {
    designTest('${c.id} in progress, complete and golden', (tester) async {
      tester.view
        ..physicalSize = const Size(_side * 3 * 2, _side * 2)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: FittedBox(
            key: const Key('frame'),
            fit: BoxFit.fill,
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                for (final state in _states)
                  SizedBox(
                    width: _side,
                    height: _side,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RawImage(
                          image: sky,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0, -.3),
                          filterQuality: FilterQuality.high,
                        ),
                        CustomPaint(
                          painter: ConstellationPainter(
                            constellation: c,
                            earned: state.earned,
                            golden: state.golden,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('frame')),
        matchesGoldenFile('goldens/constellation_${c.id}.png'),
      );
    });
  }
}
