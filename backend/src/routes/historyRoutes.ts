import { Router } from "express";
import { requireAuth } from "../middleware/authMiddleware";
import { getHistory } from "../controllers/historyController";

const router = Router();

// GET /api/history?date=YYYY-MM-DD
router.get("/", requireAuth, getHistory);

export default router;
