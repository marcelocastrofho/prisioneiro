import 'package:flutter/material.dart';
import 'screens/spectator_screen.dart';

void main() {
  runApp(const SpectatorApp());
}

class SpectatorApp extends StatelessWidget {
  const SpectatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acompanhar - Dilema do Prisioneiro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const SpectatorScreen(),
    );
  }
}