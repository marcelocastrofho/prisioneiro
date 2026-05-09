import 'package:flutter_test/flutter_test.dart';
import 'package:admin_flutter_app/main.dart';

void main() {
  testWidgets('Admin app carrega tela inicial', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminApp());

    expect(find.text("Admin - Prisoner's Dilemma"), findsOneWidget);
    expect(find.text('Criar Partida'), findsOneWidget);
  });
}
