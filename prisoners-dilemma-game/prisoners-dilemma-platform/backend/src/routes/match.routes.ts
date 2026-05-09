import { Router } from 'express';
import MatchController from '../controllers/match.controller';

const router = Router();

// Rota para criar uma nova partida
router.post('/matches', MatchController.createMatch);

// Rota para obter informações sobre uma partida específica
router.get('/matches/:matchId', MatchController.getMatch);

// Rota para submeter uma jogada
router.post('/matches/:matchId/moves', MatchController.submitMove);

// Rota para obter o status de todas as partidas
router.get('/matches', MatchController.getAllMatches);

export default router;