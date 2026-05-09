import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

const String apiBaseUrl = 'http://localhost:8080';
const String playerBaseUrl = String.fromEnvironment('PLAYER_BASE_URL', defaultValue: '');

String buildPlayerLink(String code, String playerId) {
  final base = playerBaseUrl.trim().isNotEmpty
      ? Uri.parse(playerBaseUrl)
      : Uri(
          scheme: Uri.base.scheme.isEmpty ? 'http' : Uri.base.scheme,
          host: Uri.base.host.isEmpty ? 'localhost' : Uri.base.host,
          port: 3001,
        );

  return base.replace(
    queryParameters: {
      'code': code,
      'playerId': playerId,
    },
  ).toString();
}

void main() {
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin - Dilema do Prisioneiro',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const AdminHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({Key? key}) : super(key: key);

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {

  String _ptMove(String? v) {
    switch (v) {
      case 'cooperate': return 'Cala';
      case 'betray':    return 'Confessa';
      default:          return v ?? '-';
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

  String _ptResult(Map<String, dynamic>? r) {
    if (r == null) return '-';
    return 'P1: ${r['p1']} ano(s) | P2: ${r['p2']} ano(s)';
  }

  String _ptMoves(Map<String, dynamic>? m) {
    if (m == null || m.isEmpty) return '-';
    return m.entries.map((e) => '${e.key}: ${_ptMove(e.value?.toString())}').join(' | ');
  }

  List<Map<String, dynamic>> _matches = [];
  Map<String, dynamic>? _selectedMatch;
  String? _selectedCode;
  bool _resetApiEnabled = true;
  bool _finishApiEnabled = true;
  String _status = 'Pronto';
  bool _loading = false;
  bool _autoRefresh = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refreshAll();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _timer?.cancel();
    if (!_autoRefresh) return;
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await _fetchMatches(silent: true);
      if (_selectedCode != null) {
        await _fetchMatchState(_selectedCode!, silent: true);
      }
    });
  }

  Future<void> _refreshAll() async {
    await _fetchMatches();
    if (_selectedCode != null) {
      await _fetchMatchState(_selectedCode!);
    }
  }

  Future<void> _createMatch() async {
    setState(() {
      _loading = true;
      _status = 'Criando partida...';
    });

    try {
      final res = await http.post(
        Uri.parse('$apiBaseUrl/matches'),
        headers: {'Content-Type': 'application/json'},
      );

      if (res.statusCode == 201) {
        final match = jsonDecode(res.body) as Map<String, dynamic>;
        final code = (match['code'] ?? '').toString();

        await _fetchMatches(silent: true);
        if (code.isNotEmpty) {
          await _fetchMatchState(code, silent: true);
          setState(() => _selectedCode = code);
        }

        setState(() => _status = 'Partida criada: $code');
      } else {
        setState(() => _status = 'Erro ao criar partida (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _status = 'Erro ao criar partida: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _fetchMatches({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _status = 'Carregando partidas...';
      });
    }

    try {
      final res = await http.get(Uri.parse('$apiBaseUrl/matches'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List<dynamic>;
        setState(() {
          _matches = data.cast<Map<String, dynamic>>();
          if (!silent) _status = 'Partidas atualizadas';
        });
      } else {
        setState(() => _status = 'Erro ao listar partidas (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _status = 'Erro ao listar partidas: $e');
    } finally {
      if (!silent) setState(() => _loading = false);
    }
  }

  Future<void> _fetchMatchState(String code, {bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _status = 'Consultando partida $code...';
      });
    }

    try {
      final res = await http.get(Uri.parse('$apiBaseUrl/matches/$code/state'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _selectedCode = code;
          _selectedMatch = data;
          if (!silent) _status = 'Partida $code atualizada';
        });
      } else {
        setState(() => _status = 'Partida não encontrada (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _status = 'Erro ao consultar partida: $e');
    } finally {
      if (!silent) setState(() => _loading = false);
    }
  }

  Future<void> _resetSelectedMatch() async {
    if (_selectedCode == null) return;

    setState(() {
      _loading = true;
      _status = 'Resetando partida ${_selectedCode!}...';
    });

    try {
      final res = await http.post(Uri.parse('$apiBaseUrl/matches/${_selectedCode!}/reset'));
      if (res.statusCode != 200) {
        setState(() => _resetApiEnabled = false);
      }
      if (res.statusCode == 200) {
        await _fetchMatchState(_selectedCode!, silent: true);
        await _fetchMatches(silent: true);
        setState(() => _status = 'Partida resetada');
      } else {
        setState(() => _status = 'Erro ao resetar (${res.statusCode})');
      }
    } catch (e) {
      setState(() {
        _resetApiEnabled = false;
        _status = 'Erro ao resetar: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _finishSelectedMatch() async {
    if (_selectedCode == null) return;

    setState(() {
      _loading = true;
      _status = 'Encerrando partida ${_selectedCode!}...';
    });

    try {
      final res = await http.post(Uri.parse('$apiBaseUrl/matches/${_selectedCode!}/finish'));
      if (res.statusCode != 200) {
        setState(() => _finishApiEnabled = false);
      }
      if (res.statusCode == 200) {
        await _fetchMatchState(_selectedCode!, silent: true);
        await _fetchMatches(silent: true);
        setState(() => _status = 'Partida encerrada');
      } else {
        setState(() => _status = 'Erro ao encerrar (${res.statusCode})');
      }
    } catch (e) {
      setState(() {
        _finishApiEnabled = false;
        _status = 'Erro ao encerrar: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteSelectedMatch() async {
    if (_selectedCode == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir partida'),
        content: Text('Deseja excluir a partida ${_selectedCode!}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _loading = true;
      _status = 'Excluindo partida ${_selectedCode!}...';
    });

    try {
      final code = _selectedCode!;
      final res = await http.delete(Uri.parse('$apiBaseUrl/matches/$code'));
      if (res.statusCode == 204) {
        setState(() {
          _selectedCode = null;
          _selectedMatch = null;
          _status = 'Partida excluída: $code';
        });
        await _fetchMatches(silent: true);
      } else {
        setState(() => _status = 'Erro ao excluir (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _status = 'Erro ao excluir: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _copyText(String text, String okMsg) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(okMsg)));
  }

  Widget _buildMatchCard(Map<String, dynamic> m) {
    final code = (m['code'] ?? '').toString();
    final status = (m['status'] ?? 'unknown').toString();
    final players = (m['players'] as List<dynamic>? ?? []).length;

    return Card(
      child: ListTile(
        title: Text('Código: $code'),
        subtitle: Text('Status: ${_ptStatus(status)} | Jogadores: $players/2'),
        trailing: Wrap(
          spacing: 8,
          children: [
            IconButton(
              tooltip: 'Copiar código',
              onPressed: () => _copyText(code, 'Código copiado: $code'),
              icon: const Icon(Icons.copy),
            ),
            FilledButton(
              onPressed: () => _fetchMatchState(code),
              child: const Text('Acompanhar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selectedMatch;
    final code = _selectedCode ?? '-';
    final players = (sel?['players'] as List<dynamic>? ?? []);
    final moves = (sel?['moves'] as Map<String, dynamic>? ?? {});
    final result = (sel?['result'] as Map<String, dynamic>?);
    final status = (sel?['status'] ?? '-').toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Dilema do Prisioneiro'),
        actions: [
          Row(
            children: [
              const Text('Atualização automática'),
              Switch(
                value: _autoRefresh,
                onChanged: (v) {
                  setState(() => _autoRefresh = v);
                  _startAutoRefresh();
                },
              ),
            ],
          ),
          IconButton(
            tooltip: 'Atualizar tudo',
            onPressed: _refreshAll,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : _createMatch,
                  icon: const Icon(Icons.add),
                  label: const Text('Criar Partida'),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : () => _fetchMatches(),
                  icon: const Icon(Icons.list),
                  label: const Text('Listar Partidas'),
                ),
                OutlinedButton.icon(
                  onPressed: (_loading || _selectedCode == null)
                      ? null
                      : () => _fetchMatchState(_selectedCode!),
                  icon: const Icon(Icons.visibility),
                  label: const Text('Atualizar Selecionada'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Status: $_status',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Partidas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _matches.isEmpty
                              ? const Center(child: Text('Nenhuma partida encontrada'))
                              : ListView.builder(
                                  itemCount: _matches.length,
                                  itemBuilder: (_, i) => _buildMatchCard(_matches[i]),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: sel == null
                            ? const Center(child: Text('Selecione uma partida para acompanhar'))
                            : ListView(
                                children: [
                                  Text('Acompanhando: $code', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text('Status: ${_ptStatus(status)}'),
                                  Text('Jogadores: ${players.join(', ')}'),
                                  const SizedBox(height: 12),
                                  const Text('Movimentos', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(_ptMoves(moves.isEmpty ? null : moves)),
                                  const SizedBox(height: 12),
                                  const Text('Resultado', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(result == null ? 'Sem resultado ainda' : _ptResult(result)),
                                  const Divider(height: 28),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => _copyText(code, 'Código copiado: $code'),
                                        icon: const Icon(Icons.copy),
                                        label: const Text('Copiar código'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => _copyText(
                                          buildPlayerLink(code, 'p1'),
                                          'Link P1 copiado',
                                        ),
                                        icon: const Icon(Icons.link),
                                        label: const Text('Copiar link P1'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => _copyText(
                                          buildPlayerLink(code, 'p2'),
                                          'Link P2 copiado',
                                        ),
                                        icon: const Icon(Icons.link),
                                        label: const Text('Copiar link P2'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: (_loading || !_resetApiEnabled) ? null : _resetSelectedMatch,
                                        icon: const Icon(Icons.restart_alt),
                                        label: const Text('Resetar'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: (_loading || !_finishApiEnabled) ? null : _finishSelectedMatch,
                                        icon: const Icon(Icons.stop_circle_outlined),
                                        label: const Text('Encerrar'),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _loading ? null : _deleteSelectedMatch,
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('Excluir'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}