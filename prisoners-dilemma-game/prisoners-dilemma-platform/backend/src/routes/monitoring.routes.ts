import { Router } from 'express';
import { MonitoringController } from '../controllers/monitoring.controller';

const router = Router();
const monitoringController = new MonitoringController();

// Route to get the current status of all matches
router.get('/matches', monitoringController.getMatchesStatus);

// Route to get the details of a specific match
router.get('/matches/:matchId', monitoringController.getMatchDetails);

// Route to get the real-time updates for a specific match
router.get('/matches/:matchId/updates', monitoringController.getMatchUpdates);

export default router;