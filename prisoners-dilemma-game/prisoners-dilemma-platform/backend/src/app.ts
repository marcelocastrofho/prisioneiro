import express from 'express';
import { createServer } from 'node:http';
import { randomUUID } from 'node:crypto';
import { Server } from 'socket.io';

type Move = 'cooperate' | 'betray';
type MatchStatus = 'waiting' | 'in_progress' | 'finished';

type MatchResult = {
  p1: number;
  p2: number;
};

type Match = {
  id: string;
  code: string;
  players: string[];
  moves: Record<string, Move>;
  status: MatchStatus;
  result?: MatchResult;
};

const app = express();
const server = createServer(app);

const allowedOriginPatterns = [
  /^http:\/\/localhost(?::\d+)?$/,
  /^http:\/\/127\.0\.0\.1(?::\d+)?$/,
  /^http:\/\/192\.168\.\d+\.\d+(?::\d+)?$/,
  /^http:\/\/10\.\d+\.\d+\.\d+(?::\d+)?$/,
  /^http:\/\/172\.(1[6-9]|2\d|3[0-1])\.\d+\.\d+(?::\d+)?$/,
];

function isAllowedOrigin(origin?: string): boolean {
  if (!origin) return true;
  return allowedOriginPatterns.some((pattern) => pattern.test(origin));
}

const io = new Server(server, {
  cors: {
    origin: (origin, callback) => {
      if (isAllowedOrigin(origin)) {
        callback(null, true);
        return;
      }
      callback(new Error(`Origin não permitida por CORS: ${origin}`));
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  },
});

app.use(express.json());

app.use((req, res, next) => {
  const origin = req.headers.origin;

  if (origin && isAllowedOrigin(origin)) {
    res.setHeader('Access-Control-Allow-Origin', origin);
    res.setHeader('Vary', 'Origin');
    res.setHeader('Access-Control-Allow-Credentials', 'true');
    res.setHeader(
      'Access-Control-Allow-Headers',
      'Origin, X-Requested-With, Content-Type, Accept, Authorization'
    );
    res.setHeader(
      'Access-Control-Allow-Methods',
      'GET, POST, PUT, PATCH, DELETE, OPTIONS'
    );
  }

  if (req.method === 'OPTIONS') {
    if (origin && !isAllowedOrigin(origin)) {
      return res.status(403).json({ error: `Origin não permitida por CORS: ${origin}` });
    }
    return res.sendStatus(204);
  }

  if (origin && !isAllowedOrigin(origin)) {
    return res.status(403).json({ error: `Origin não permitida por CORS: ${origin}` });
  }

  next();
});

const matches = new Map<string, Match>();

function generateCode(length: number = 6): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let code = '';

  do {
    code = Array.from({ length }, () => chars[Math.floor(Math.random() * chars.length)]).join('');
  } while (matches.has(code));

  return code;
}

function calculateResult(moveA: Move, moveB: Move): MatchResult {
  if (moveA === 'cooperate' && moveB === 'cooperate') {
    return { p1: 1, p2: 1 };
  }

  if (moveA === 'betray' && moveB === 'betray') {
    return { p1: 5, p2: 5 };
  }

  if (moveA === 'betray' && moveB === 'cooperate') {
    return { p1: 0, p2: 10 };
  }

  return { p1: 10, p2: 0 };
}

app.get('/', (_req, res) => {
  res.json({ ok: true, service: 'backend' });
});

app.get('/matches', (_req, res) => {
  res.json(Array.from(matches.values()));
});

app.post('/matches', (req, res) => {
  const requestedCode = (req.body?.code ?? '').toString().trim().toUpperCase();
  const code = requestedCode || generateCode();

  if (matches.has(code)) {
    return res.status(409).json({ error: 'Código já existe' });
  }

  const match: Match = {
    id: randomUUID(),
    code,
    players: [],
    moves: {},
    status: 'waiting',
  };

  matches.set(code, match);
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(201).json(match);
});

app.get('/matches/:code/state', (req, res) => {
  const code = req.params.code;
  const match = matches.get(code);

  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  return res.json(match);
});

app.post('/matches/join', (req, res) => {
  const code = (req.body?.code ?? '').toString().trim().toUpperCase();
  const playerId = (req.body?.playerId ?? '').toString().trim();

  if (!code || !playerId) {
    return res.status(400).json({ error: 'code e playerId são obrigatórios' });
  }

  const match = matches.get(code);
  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  if (match.players.includes(playerId)) {
    io.to(code).emit('match_update', match);
    return res.status(200).json(match);
  }

  if (match.players.length >= 2) {
    return res.status(409).json({ error: 'Partida lotada' });
  }

  match.players.push(playerId);

  if (match.players.length === 2 && match.status !== 'finished') {
    match.status = 'in_progress';
  }

  io.to(code).emit('match_update', match);
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(200).json(match);
});

app.post('/matches/move', (req, res) => {
  const code = (req.body?.code ?? '').toString().trim().toUpperCase();
  const playerId = (req.body?.playerId ?? '').toString().trim();
  const move = (req.body?.move ?? '').toString().trim() as Move;

  if (!code || !playerId || !move) {
    return res.status(400).json({ error: 'code, playerId e move são obrigatórios' });
  }

  if (move !== 'cooperate' && move !== 'betray') {
    return res.status(400).json({ error: 'move inválido' });
  }

  const match = matches.get(code);
  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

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

  const playerA = match.players[0];
  const playerB = match.players[1];

  if (playerA && playerB && match.moves[playerA] && match.moves[playerB]) {
    match.result = calculateResult(match.moves[playerA], match.moves[playerB]);
    match.status = 'finished';
  }

  io.to(code).emit('match_update', match);
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(200).json(match);
});


app.post('/matches/:code/reset', (req, res) => {
  const code = req.params.code;
  const match = matches.get(code);

  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  match.moves = {};
  match.result = undefined;
  match.status = match.players.length >= 2 ? 'in_progress' : 'waiting';

  io.to(code).emit('match_update', match);
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(200).json(match);
});


app.post('/matches/:code/finish', (req, res) => {
  const code = req.params.code;
  const match = matches.get(code);

  if (!match) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  match.status = 'finished';

  io.to(code).emit('match_update', match);
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(200).json(match);
});

app.delete('/matches/:code', (req, res) => {
  const code = req.params.code;
  const existed = matches.delete(code);

  if (!existed) {
    return res.status(404).json({ error: 'Partida não encontrada' });
  }

  io.to(code).emit('match_deleted', { code });
  io.emit('matches_update', Array.from(matches.values()));
  return res.status(204).send();
});

io.on('connection', (socket) => {
  socket.on('join_match', (payload: { code?: string; playerId?: string }) => {
    const code = (payload?.code ?? '').toString().trim().toUpperCase();
    if (!code) return;

    socket.join(code);

    const match = matches.get(code);
    if (match) {
      socket.emit('match_update', match);
    }
  });
});

const port = Number(process.env.PORT || 8080);

server.listen(port, '0.0.0.0', () => {
  console.log(`Backend online na porta ${port}`);
});
