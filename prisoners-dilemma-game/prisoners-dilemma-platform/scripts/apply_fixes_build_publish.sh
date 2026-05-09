#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

BACKEND_FILE="$ROOT/backend/src/app.ts"
ADMIN_FILE="$ROOT/apps/admin_flutter_app/lib/main.dart"
PLAYER_FILE="$ROOT/apps/player_flutter_app/lib/main.dart"

echo "== Aplicando correções no backend =="
python3 - "$BACKEND_FILE" <<'PY'
import sys
import shutil
from pathlib import Path

backend = Path(sys.argv[1])
txt = backend.read_text(encoding="utf-8")
shutil.copy2(backend, backend.with_suffix(".ts.bak"))

def replace_route_block(text: str, signature: str, new_block: str) -> str:
    start = text.find(signature)
    if start == -1:
        return text

    arrow = text.find("=>", start)
    brace_start = text.find("{", arrow)
    if arrow == -1 or brace_start == -1:
        return text

    depth = 0
    end_brace = -1
    for i in range(brace_start, len(text)):
        c = text[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                end_brace = i
                break

    if end_brace == -1:
        return text

    end = text.find(");", end_brace)
    if end == -1:
        return text

    end += 2
    return text[:start] + new_block + text[end:]

move_route = """app.post('/matches/move', (req, res) => {
  const { code, playerId, move } = req.body as {
    code?: string;
    playerId?: string;
    move?: string;
  };

  if (!code || !playerId || !move) {
    return res.status(400).json({ error: 'code, playerId e move são obrigatórios' });
  }

  if (!['cooperate', 'betray'].includes(move)) {
    return res.status(400).json({ error: 'move inválido' });
  }

  const match = matches.get(code);
  if (!match) return res.status(404).json({ error: 'Partida não encontrada' });

  if (!match.players.includes(playerId)) {
    return res.status(403).json({ error: 'Jogador não faz parte da partida' });
  }

  if (match.status === 'finished') {
    return res.status(409).json({ error: 'Partida já finalizada' });
  }

  if (match.moves[playerId]) {
    return res.status(409).json({ error: 'Jogador já enviou jogada nesta rodada' });
  }

  match.moves[playerId] = move;

  const [playerA, playerB] = match.players;
  const moveA = playerA ? match.moves[playerA] : undefined;
  const moveB = playerB ? match.moves[playerB] : undefined;

  if (moveA && moveB) {
    let p1Score: number;
    let p2Score: number;

    if (moveA === 'cooperate' && moveB === 'cooperate') {
      p1Score = 3;
      p2Score = 3;
    } else if (moveA === 'betray' && moveB === 'betray') {
      p1Score = 1;
      p2Score = 1;
    } else if (moveA === 'betray' && moveB === 'cooperate') {
      p1Score = 5;
      p2Score = 0;
    } else {
      p1Score = 0;
      p2Score = 5;
    }

    match.result = { p1: p1Score, p2: p2Score };
    match.status = 'finished';
  }

  io.to(code).emit('match_update', match);
  return res.status(200).json(match);
});"""

delete_route = """app.delete('/admin/matches/:code', (req, res) => {
  const { code } = req.params;

  const match = matches.get(code);
  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  matches.delete(code);
  io.to(code).emit('match_deleted', { code });
  return res.status(204).send();
});"""

txt = replace_route_block(txt, "app.post('/matches/move'", move_route)

if "app.delete('/admin/matches/:code'" not in txt:
    if "app.get('/matches/:code/state'" in txt:
        txt = txt.replace("app.get('/matches/:code/state'", delete_route + "\n\napp.get('/matches/:code/state'", 1)
    elif "app.listen(" in txt:
        txt = txt.replace("app.listen(", delete_route + "\n\napp.listen(", 1)
    else:
        txt += "\n\n" + delete_route + "\n"

backend.write_text(txt, encoding="utf-8")
print("OK: backend corrigido")
PY

echo "== Validando arquivos esperados =="
grep -q "_deleteSelectedMatch" "$ADMIN_FILE" || { echo "ERRO: método _deleteSelectedMatch não encontrado no admin"; exit 1; }
grep -q "_loading ? null : _deleteSelectedMatch" "$ADMIN_FILE" || { echo "ERRO: botão Excluir não está ligado ao _deleteSelectedMatch"; exit 1; }
grep -q "void _initSocket()" "$PLAYER_FILE" || { echo "ERRO: _initSocket não encontrado no player"; exit 1; }

echo "== Admin Flutter =="
cd "$ROOT/apps/admin_flutter_app"
flutter pub get
flutter analyze
flutter test

echo "== Player Flutter =="
cd "$ROOT/apps/player_flutter_app"
flutter pub get
flutter analyze
flutter test

echo "== Backend =="
cd "$ROOT/backend"
npm install

echo "== Publicando com Docker Compose =="
cd "$ROOT"
docker compose -f infra/docker-compose.yml down --remove-orphans
docker compose -f infra/docker-compose.yml build --no-cache
docker compose -f infra/docker-compose.yml up -d --force-recreate
docker compose -f infra/docker-compose.yml ps

echo "== Concluído =="
echo "Admin:  http://localhost:3000"
echo "Player: http://localhost:3001"
echo "API:    http://localhost:8080"
