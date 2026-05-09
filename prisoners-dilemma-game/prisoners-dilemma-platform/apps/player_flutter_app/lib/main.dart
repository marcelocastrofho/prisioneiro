import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

Uri _apiBaseUri() {
  if (apiBaseUrl.trim().isNotEmpty) {
    return Uri.parse(apiBaseUrl);
  }

  return Uri(
    scheme: Uri.base.scheme.isEmpty ? 'http' : Uri.base.scheme,
    host: Uri.base.host.isEmpty ? 'localhost' : Uri.base.host,
    port: 8080,
  );
}

Uri buildApiUri(String path) {
  final normalized = path.startsWith('/') ? path : '/$path';
  return _apiBaseUri().replace(path: normalized);
}

String get apiSocketUrl => _apiBaseUri().toString();

void main() {
  runApp(const PlayerApp());
}

class PlayerApp extends StatelessWidget {
  const PlayerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Player App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const JoinMatchPage(),
    );
  }
}

class JoinMatchPage extends StatefulWidget {
  const JoinMatchPage({Key? key}) : super(key: key);

  @override
  State<JoinMatchPage> createState() => _JoinMatchPageState();
}

class _JoinMatchPageState extends State<JoinMatchPage> {
  final _codeController = TextEditingController();
  final _playerController = TextEditingController();
  bool _loading = false;
  bool _autoNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreSession();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _playerController.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final qp = Uri.base.queryParameters;

    final code = (qp['code'] ?? prefs.getString('last_code') ?? '').trim();
    final playerId = (qp['playerId'] ?? prefs.getString('last_player') ?? '').trim();

    if (!mounted) return;

    _codeController.text = code;
    _playerController.text = playerId;

    if (!_autoNavigated && code.isNotEmpty && playerId.isNotEmpty) {
      _autoNavigated = true;
      await _joinMatch(code: code, playerId: playerId, autoNavigate: true);
    }
  }

  Future<void> _saveSession(String code, String playerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_code', code);
    await prefs.setString('last_player', playerId);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('last_code');
    await prefs.remove('last_player');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sessão limpa')),
    );
  }

  void _goToGame(String code, String playerId) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GamePlayPage(code: code, playerId: playerId),
      ),
    );
  }

  Future<void> _joinMatch({
    String? code,
    String? playerId,
    bool autoNavigate = false,
  }) async {
    final finalCode = (code ?? _codeController.text).trim();
    final finalPlayerId = (playerId ?? _playerController.text).trim();

    if (finalCode.isEmpty || finalPlayerId.isEmpty) {
      if (!autoNavigate && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informe código e playerId')),
        );
      }
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await http.post(
        buildApiUri('/matches/join'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'code': finalCode,
          'playerId': finalPlayerId,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        await _saveSession(finalCode, finalPlayerId);
        _goToGame(finalCode, finalPlayerId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao entrar (${response.statusCode})')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao entrar: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = Uri.base.queryParameters;
    final fromLink = query['code'] != null && query['playerId'] != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Player App'),
        actions: [
          IconButton(
            onPressed: _clearSession,
            tooltip: 'Limpar sessão',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (fromLink) ...[
                  const Text(
                    'Link detectado. Tentando entrar automaticamente...',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: _codeController,
                  decoration: const InputDecoration(labelText: 'Código da partida'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _playerController,
                  decoration: const InputDecoration(labelText: 'Player ID'),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : () => _joinMatch(),
                  child: Text(_loading ? 'Entrando...' : 'Entrar na partida'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GamePlayPage extends StatefulWidget {
  final String code;
  final String playerId;

  const GamePlayPage({
    Key? key,
    required this.code,
    required this.playerId,
  }) : super(key: key);

  @override
  State<GamePlayPage> createState() => _GamePlayPageState();
}

class _GamePlayPageState extends State<GamePlayPage> {
  io.Socket? _socket;
  Map<String, dynamic>? _liveMatch;
  late Future<Map<String, dynamic>> _matchState;
  bool _sendingMove = false;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _matchState = _fetchMatchState();
    _initSocket();
    _startPolling();
  }

  void _initSocket() {
    _socket = io.io(
      apiSocketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      _socket!.emit('join_match', {
        'code': widget.code,
        'playerId': widget.playerId,
      });
    });

    _socket!.on('match_update', (data) {
      if (!mounted || data is! Map) return;
      final match = Map<String, dynamic>.from(data);
      if ((match['code'] ?? '').toString() != widget.code) return;

      setState(() {
        _liveMatch = match;
        _matchState = Future.value(match);
      });
    });

    _socket!.on('match_deleted', (data) async {
      if (!mounted || data is! Map) return;
      final code = (data['code'] ?? '').toString();
      if (code != widget.code) return;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('last_code');
      await prefs.remove('last_player');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partida excluída pelo administrador')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const JoinMatchPage()),
      );
    });
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!mounted) return;
      try {
        final match = await _fetchMatchState();
        if (!mounted) return;

        setState(() {
          _liveMatch = match;
          _matchState = Future.value(match);
        });
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _socket?.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchMatchState() async {
    final response = await http.get(buildApiUri('/matches/${widget.code}/state'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Falha ao carregar partida (${response.statusCode})');
  }

  Future<void> _refresh() async {
    final match = await _fetchMatchState();
    if (!mounted) return;

    setState(() {
      _liveMatch = match;
      _matchState = Future.value(match);
    });
  }

  Future<void> _makeMove(String move) async {
    setState(() => _sendingMove = true);

    try {
      final response = await http.post(
        buildApiUri('/matches/move'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'code': widget.code,
          'playerId': widget.playerId,
          'move': move,
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _refresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Jogada recusada (${response.statusCode})')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao jogar: $e')),
      );
    } finally {
      if (mounted) setState(() => _sendingMove = false);
    }
  }

  Future<void> _leaveMatch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('last_code');
    await prefs.remove('last_player');

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const JoinMatchPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Partida ${widget.code} (${widget.playerId})'),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _leaveMatch,
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _matchState,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _liveMatch == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError && _liveMatch == null) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final match = _liveMatch ?? (snapshot.data ?? <String, dynamic>{});
          final status = (match['status'] ?? '-').toString();
          final players = (match['players'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
          final moves = (match['moves'] as Map<String, dynamic>? ?? {});
          final result = match['result'] as Map<String, dynamic>?;

          final myMove = moves[widget.playerId]?.toString();
          final playerIndex = players.indexOf(widget.playerId);
          final scoreKey = playerIndex == 1 ? 'p2' : 'p1';
          final myScore = result != null ? result[scoreKey] : null;

          final canPlay = status == 'in_progress' &&
              players.contains(widget.playerId) &&
              myMove == null &&
              !_sendingMove;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Status: $status', style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 12),
                    Text(
                      players.isEmpty ? 'Jogadores: nenhum' : 'Jogadores: ${players.join(', ')}',
                    ),
                    const SizedBox(height: 12),
                    if (players.length < 2)
                      const Text('Aguardando outro jogador entrar...'),
                    if (players.length >= 2 && myMove == null && status == 'in_progress')
                      const Text('Aguardando sua jogada...'),
                    if (myMove != null && status == 'in_progress')
                      const Text('Você já jogou. Aguardando o outro jogador...'),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: canPlay ? () => _makeMove('cooperate') : null,
                      child: const Text('Cala'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: canPlay ? () => _makeMove('betray') : null,
                      child: const Text('Confessa'),
                    ),
                    if (result != null) ...[
                      const SizedBox(height: 28),
                      Text(
                        'Resultado: você fez $myScore pontos',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Resultado bruto: ${result.toString()}'),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
