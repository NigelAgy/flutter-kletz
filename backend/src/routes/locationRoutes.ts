import { Router } from "express";
import { requireAuth } from "../middleware/authMiddleware";
import { updateLocation } from "../controllers/locationController";
import { getNearbyUsers } from "../controllers/locationController";

const router = Router();

router.post("/", requireAuth, updateLocation);
router.get("/nearby", requireAuth, getNearbyUsers);

export default router;
