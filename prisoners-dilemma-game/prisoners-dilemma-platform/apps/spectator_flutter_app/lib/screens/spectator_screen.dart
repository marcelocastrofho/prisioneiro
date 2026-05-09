import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/match_state.dart';
import '../widgets/payoff_matrix.dart';

class SpectatorScreen extends StatefulWidget {
  const SpectatorScreen({super.key});

  @override
  State<SpectatorScreen> createState() => _SpectatorScreenState();
}

class _SpectatorScreenState extends State<SpectatorScreen> {
  final _codeCtrl = TextEditingController();
  final String apiBaseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  Timer? _timer;
  MatchStateModel? _match;
  String? _error;
  bool _loading = false;

  String _ptMove(String? v) {
    switch (v) {
      case 'cooperate': return 'Cala';
      case 'betray':    return 'Confessa';
      default:          return '-';
    }
  }

  String _ptStatus(String v) {
    switch (v) {
      case 'waiting':     return 'Aguardando jogadores';
      case 'in_progress': return 'Em andamento';
      case 'finished':    return 'Finalizada';
      default:            return v;
    }
  }

  Future<void> _refresh() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() { _loading = true; _error = null; });

    try {
      final res = await http.get(Uri.parse('$apiBaseUrl/matches/$code/state'));
      if (res.statusCode != 200) throw Exception('Partida não encontrada (${res.statusCode})');
      setState(() => _match = MatchStateModel.fromJson(jsonDecode(res.body)));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _startWatching() {
    _timer?.cancel();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p1 = _match?.players.isNotEmpty == true ? _match!.players[0] : 'p1';
    final p2 = _match?.players.length == 2 ? _match!.players[1] : 'p2';
    final moveP1 = _match?.moves[p1];
    final moveP2 = _match?.moves[p2];
    final bothPlayed = moveP1 != null && moveP2 != null;

    String situacao = 'Aguardando jogadas...';
    if (bothPlayed) {
      final r1 = _match!.result?['p1'];
      final r2 = _match!.result?['p2'];
      situacao = 'Resultado: $p1 = $r1 pts | $p2 = $r2 pts';
    } else if (moveP1 != null) {
      situacao = '$p1 já jogou. Aguardando $p2...';
    } else if (moveP2 != null) {
      situacao = '$p2 já jogou. Aguardando $p1...';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Acompanhar Partida')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Código da partida',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _startWatching,
                  child: const Text('Acompanhar'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_match != null) ...[
              const SizedBox(height: 8),
              Text('Status: ${_ptStatus(_match!.status)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('Jogadores: ${_match!.players.join(' vs ')}'),
              const SizedBox(height: 8),
              Text('Escolha de $p1: ${_ptMove(moveP1)}'),
              Text('Escolha de $p2: ${_ptMove(moveP2)}'),
              const SizedBox(height: 8),
              Text(situacao, style: const TextStyle(fontStyle: FontStyle.italic)),
              const SizedBox(height: 20),
              PayoffMatrix(moveP1: moveP1, moveP2: moveP2),
            ],
          ],
        ),
      ),
    );
  }
}
