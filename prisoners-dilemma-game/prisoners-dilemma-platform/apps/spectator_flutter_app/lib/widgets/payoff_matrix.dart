import 'package:flutter/material.dart';

class PayoffMatrix extends StatelessWidget {
  final String? moveP1;
  final String? moveP2;

  const PayoffMatrix({super.key, this.moveP1, this.moveP2});

  bool get _bothPlayed => moveP1 != null && moveP2 != null;

  bool _isFinalCell(String rowMove, String colMove) =>
      moveP1 == rowMove && moveP2 == colMove;

  Color _cellColor(String rowMove, String colMove) {
    if (_bothPlayed && _isFinalCell(rowMove, colMove)) {
      return Colors.green.withValues(alpha: 0.35);
    }
    final p1Marked = moveP1 == rowMove;
    final p2Marked = moveP2 == colMove;
    if (p1Marked || p2Marked) {
      return Colors.yellow.withValues(alpha: 0.35);
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    Widget cell(String topLabel, int topYears, String botLabel, int botYears,
        String rowMove, String colMove) {
      final color = _cellColor(rowMove, colMove);
      final isFinal = _bothPlayed && _isFinalCell(rowMove, colMove);
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isFinal ? Colors.green : Colors.black26,
            width: isFinal ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(topLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
            Text('$topYears ano${topYears == 1 ? '' : 's'}',
                style: TextStyle(
                    fontSize: 12,
                    color: topYears == 0
                        ? Colors.green[800]
                        : topYears >= 10
                            ? Colors.red[800]
                            : Colors.orange[800])),
            const Divider(height: 12),
            Text(botLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
            Text('$botYears ano${botYears == 1 ? '' : 's'}',
                style: TextStyle(
                    fontSize: 12,
                    color: botYears == 0
                        ? Colors.green[800]
                        : botYears >= 10
                            ? Colors.red[800]
                            : Colors.orange[800])),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Matriz do Dilema',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          '⚠️ Valores em anos de prisão — quanto menor, melhor para o jogador.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        Table(
          columnWidths: const {0: IntrinsicColumnWidth()},
          children: [
            TableRow(children: [
              const SizedBox(),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.indigo.withValues(alpha: 0.1),
                child: const Center(
                    child: Text('P2: Cala',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.indigo.withValues(alpha: 0.1),
                child: const Center(
                    child: Text('P2: Confessa',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ),
            ]),
            TableRow(children: [
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.indigo.withValues(alpha: 0.1),
                child: const Center(
                    child: Text('P1: Cala',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ),
              cell('P1', 1, 'P2', 1, 'cooperate', 'cooperate'),
              cell('P1', 10, 'P2', 0, 'cooperate', 'betray'),
            ]),
            TableRow(children: [
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.indigo.withValues(alpha: 0.1),
                child: const Center(
                    child: Text('P1: Confessa',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ),
              cell('P1', 0, 'P2', 10, 'betray', 'cooperate'),
              cell('P1', 5, 'P2', 5, 'betray', 'betray'),
            ]),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _legend(Colors.green.withValues(alpha: 0.35), 'Resultado final'),
            const SizedBox(width: 16),
            _legend(Colors.yellow.withValues(alpha: 0.35), 'Escolha do jogador'),
          ],
        ),
      ],
    );
  }

Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16, 
          height: 16, 
          decoration: BoxDecoration(
            color: color, // <-- Cor movida para dentro do BoxDecoration!
            border: Border.all(color: Colors.black26),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
