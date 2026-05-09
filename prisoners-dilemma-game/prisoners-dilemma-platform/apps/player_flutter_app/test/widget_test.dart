import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart' as app;

void main() {
  testWidgets('Player app inicia sem erro', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.byType(WidgetsApp), findsOneWidget);
  });
}
