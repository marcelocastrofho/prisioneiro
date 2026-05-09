import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String? resultMessage;

  void _handleCooperate() {
    setState(() {
      resultMessage = 'You chose to Cooperate!';
    });
  }

  void _handleBetray() {
    setState(() {
      resultMessage = 'You chose to Betray!';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _handleCooperate,
              child: const Text('Cooperar'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _handleBetray,
              child: const Text('Trair'),
            ),
            if (resultMessage != null) ...[
              const SizedBox(height: 40),
              Text(
                resultMessage!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
