import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps a draft screen at the design size, captured at twice that so fine
/// stars stay sharp, and compares it with `goldens/<name>.png`.
Future<void> expectDraft(WidgetTester tester, String name, Widget draft) async {
  tester.view
    ..physicalSize = const Size(822, 1828)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(411, 914)),
        child: FittedBox(
          key: const Key('frame'),
          fit: BoxFit.fill,
          child: SizedBox(width: 411, height: 914, child: draft),
        ),
      ),
    ),
  );
  await tester.pump();
  await expectLater(
    find.byKey(const Key('frame')),
    matchesGoldenFile('goldens/$name.png'),
  );
}
