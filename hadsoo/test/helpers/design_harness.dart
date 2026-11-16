import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// flutter_test turns shadow blur off, but the design has blurred shadows. The
/// flag must be back to its default before the test body ends.
void designTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  });
}
