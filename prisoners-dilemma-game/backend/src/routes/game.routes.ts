import { Router } from 'express';
import { playGame } from '../controllers/game.controller';

const router = Router();

router.post('/play', playGame);

export default router;