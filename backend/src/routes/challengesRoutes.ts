import express from "express";
import { personal, extra, daily } from "../controllers/challengesController";
import { requireAuth } from "../middleware/authMiddleware";

const router = express.Router();

router.get("/personal", requireAuth, personal);
router.post("/extra", requireAuth, extra);
router.post("/daily", requireAuth, daily);

export default router;
