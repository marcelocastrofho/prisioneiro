import { Router } from 'express';
import { AdminController } from '../controllers/admin.controller';

const router = Router();

// Rota para criar uma nova partida
router.post('/matches', AdminController.createMatch);

// Rota para gerar códigos para as partidas
router.post('/matches/codes', AdminController.generateCodes);

// Rota para listar todas as partidas
router.get('/matches', AdminController.listMatches);

// Rota para obter detalhes de uma partida específica
router.get('/matches/:id', AdminController.getMatchDetails);

export default router;