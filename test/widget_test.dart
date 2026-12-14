import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/app.dart';

void main() {
  testWidgets('builds the local-only app shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NutriVisionApp()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
