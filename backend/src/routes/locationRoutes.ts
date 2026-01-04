import { Router } from "express";
import { requireAuth } from "../middleware/authMiddleware";
import { updateLocation } from "../controllers/locationController";

const router = Router();

router.post("/", requireAuth, updateLocation);

export default router;
