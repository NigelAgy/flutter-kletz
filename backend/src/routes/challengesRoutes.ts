import express from "express";
import {
  personal,
  random,
  daily,
  completeChallenge,
} from "../controllers/challengesController";
import { requireAuth } from "../middleware/authMiddleware";

const router = express.Router();

router.get("/personal", requireAuth, personal);
router.get("/extra", requireAuth, random);
router.get("/random", requireAuth, random);
router.get("/daily", requireAuth, daily);
router.post("/:userChallengeId/complete", requireAuth, completeChallenge);

export default router;
