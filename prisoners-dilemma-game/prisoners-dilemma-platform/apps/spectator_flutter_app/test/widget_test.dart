// filepath: /Users/marcelogcastro/Desktop/FHO/2026/SIF093-Desenvolvimento_de_Aplicativos_em_Disp  - 7AB - Terca - LabC2  e Sexta - LabC4/prisioneiro/prisoners-dilemma-game/prisoners-dilemma-platform/apps/spectator_flutter_app/test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:spectator_flutter_app/main.dart';

void main() {
  testWidgets('renderiza tela inicial do spectator', (WidgetTester tester) async {
    await tester.pumpWidget(const SpectatorApp());

    expect(find.text('Acompanhar Partida'), findsOneWidget);
    expect(find.text('Código da partida'), findsOneWidget);
    expect(find.text('Acompanhar'), findsOneWidget);
  });
}
