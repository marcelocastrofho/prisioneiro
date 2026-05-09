import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:prisoners_dilemma_game/screens/game_screen.dart';

void main() {
  testWidgets('Game screen has Cooperate and Betray buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));

    final cooperateButtonFinder = find.text('Cooperar');
    final betrayButtonFinder = find.text('Trair');

    expect(cooperateButtonFinder, findsOneWidget);
    expect(betrayButtonFinder, findsOneWidget);
  });

  testWidgets('Pressing Cooperate button shows result', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));

    final cooperateButtonFinder = find.text('Cooperar');
    await tester.tap(cooperateButtonFinder);
    await tester.pump();

    expect(find.text('You chose to Cooperate!'), findsOneWidget);
  });

  testWidgets('Pressing Betray button shows result', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));

    final betrayButtonFinder = find.text('Trair');
    await tester.tap(betrayButtonFinder);
    await tester.pump();

    expect(find.text('You chose to Betray!'), findsOneWidget);
  });
}
