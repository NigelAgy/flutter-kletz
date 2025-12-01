import express from "express";
import {
  register,
  login,
  verifyCode,
  refresh,
  logout,
  me,
} from "../controllers/authController";
import { requireAuth } from "../middleware/authMiddleware";

const router = express.Router();

router.post("/register", register);
router.post("/login", login);
router.post("/verify-code", verifyCode);
router.post("/refresh", refresh);
router.post("/logout", logout);
router.get("/me", requireAuth, me);

export default router;
