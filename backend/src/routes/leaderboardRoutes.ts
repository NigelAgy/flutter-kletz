import express from "express";
import { getLeaderboard } from "../controllers/leaderboardController";
import { requireAuth } from "../middleware/authMiddleware";

const router = express.Router();

router.get("/", requireAuth, getLeaderboard);

export default router;
