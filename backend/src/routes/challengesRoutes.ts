import express from 'express';
import {
  personal,
  random,
  daily,
  completeChallenge,
  connectionChallenge,
} from '../controllers/challengesController';
import { requireAuth } from '../middleware/authMiddleware';

const router = express.Router();

router.get('/personal', requireAuth, personal);
router.get('/extra', requireAuth, random);
router.get('/daily', requireAuth, daily);
router.get('/connection', connectionChallenge); // No auth required for connection challenges
router.post('/:userChallengeId/complete', requireAuth, completeChallenge);

export default router;
