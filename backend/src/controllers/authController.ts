import { Request, Response } from "express";
import { Prisma } from "../generated/prisma/client";
import prisma from "../prisma";
import crypto from "crypto";
import {
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
} from "../utils/tokenUtils";
import { ENV } from "../config/env";
import { ChallengeType } from "../constants/databaseConstants";
import {
  MINIMUM_AGE,
  VERIFICATION_CODE_EXPIRES_AT,
} from "../constants/defualtValues";
import bcrypt from "bcryptjs";
import { generateVerificationCode } from "../utils/emailServiceUtils";
import { sendVerificationEmail } from "../services/emailService";

/**
 * Helper to compute expiry time for refresh session (Date)
 */
function computeRefreshExpiry() {
  // parse REFRESH_TOKEN_EXPIRES_IN roughly; for simplicity use 30 days if env uses "30d"
  // We'll set server-side expiry consistently: Date.now + 30 days
  // If you want exact parsing, use ms or dayjs packages.
  const days = ENV.REFRESH_TOKEN_EXPIRES_IN.includes("d")
    ? Number(ENV.REFRESH_TOKEN_EXPIRES_IN.replace(/\D/g, "")) || 30
    : 30;
  const expiresAt = new Date(Date.now() + days * 24 * 60 * 60 * 1000);
  return expiresAt;
}

/**
 * Handles user registration
 *
 * Endpoint: POST /api/auth/register
 *
 * @param {Request} req - Express request object for incoming request details.
 * @param {Response} res - Express response object for sending back HTTP response.
 *
 * @returns {Promise<Response>} The response object with status and message.
 */
export const register = async (req: Request, res: Response) => {
  const { email, username, birthdate } = req.body;
  if (!email || !username || !birthdate)
    return res
      .status(400)
      .json({ message: "email, username or birthdate is missing" });

  const birthdateObject = new Date(birthdate);
  if (isNaN(birthdateObject.valueOf())) {
    return res.status(400).json({
      message: "Invalid birthdate format",
    });
  }

  const today = new Date();
  let age = today.getFullYear() - birthdateObject.getFullYear();

  if (
    today.getMonth() < birthdateObject.getMonth() ||
    (today.getMonth() === birthdateObject.getMonth() &&
      today.getDate() < birthdateObject.getDate())
  ) {
    age--;
  }

  if (age < MINIMUM_AGE)
    return res.status(400).json({
      message: `User must be at least ${MINIMUM_AGE} years old`,
    });

  const emailNormalized = String(email).trim().toLowerCase();
  let user = await prisma.user.findUnique({
    where: {
      email: emailNormalized,
    },
  });

  if (user && user.verified) {
    return res
      .status(409)
      .json({ message: "User with this email already exists" });
  }

  if (!user) {
    user = await prisma.user.create({
      data: {
        email: emailNormalized,
        username: String(username).trim(),
        birthdate: birthdateObject,
        verified: false,
        streak: 0,
      },
    });
  }

  const normalizedUsername = String(username).trim();
  if (user.username !== normalizedUsername) {
    user = await prisma.user.update({
      where: { id: user.id },
      data: { username: normalizedUsername },
    });
  }

  // Keep this commented out untill cron jobs are implemented.
  // assignChallenges(user)

  // GENERATE VERIFICATION CODE AND STORE IN DB
  const saltRounds = 10;
  const code = generateVerificationCode();
  const codeHash = await bcrypt.hash(code, saltRounds);

  const verificationCode = await prisma.verification_code.create({
    data: {
      user_id: user.id,
      code_hash: codeHash,
      expires_at: VERIFICATION_CODE_EXPIRES_AT(),
      used: false,
      user_agent: req.headers["user-agent"] || null,
    },
  });

  // SEND VERIFICATION EMAIL TO USER WITH VERIFICATION CODE
  const sentSuccessful = await sendVerificationEmail(emailNormalized, code);
  if (!sentSuccessful)
    return res.status(500).json({
      message: "Failed to sent verification email",
    });

  return res.status(200).json({
    verificationSent: true,
    expires_at: verificationCode.expires_at,
  });
};

/**
 * POST /api/auth/login
 * body: { email }
 * (No password flow)
 */
export const login = async (req: Request, res: Response) => {
  const { email } = req.body;
  if (!email) return res.status(400).json({ message: "email required" });

  const emailNormalized = String(email).trim().toLowerCase();
  const user = await prisma.user.findUnique({
    where: { email: emailNormalized },
  });

  if (!user) return res.status(404).json({ message: "User not found" });
  if (!user.verified)
    return res.status(400).json({ message: "User is not verified" });

  const saltRounds = 10;
  const code = generateVerificationCode();
  const codeHash = await bcrypt.hash(code, saltRounds);

  const verificationCode = await prisma.verification_code.create({
    data: {
      user_id: user.id,
      code_hash: codeHash,
      expires_at: VERIFICATION_CODE_EXPIRES_AT(),
      used: false,
      user_agent: req.headers["user-agent"] || null,
    },
  });

  // SEND VERIFICATION EMAIL TO USER WITH VERIFICATION CODE
  const sentSuccessful = await sendVerificationEmail(emailNormalized, code);
  if (!sentSuccessful)
    return res.status(500).json({
      message: "Failed to sent verification email",
    });

  return res.status(200).json({
    verificationSent: true,
    expires_at: verificationCode.expires_at,
  });
};

export const verifyCode = async (req: Request, res: Response) => {
  const { email, code } = req.body;
  if (!email || !code)
    return res
      .status(400)
      .json({ message: "email or verification is missing." });

  const emailNormalized = String(email).trim().toLowerCase();

  const user = await prisma.user.findUnique({
    where: { email: emailNormalized },
  });
  if (!user) return res.status(400).json({ message: "user not found" });

  const verificationCode = await prisma.verification_code.findFirst({
    where: { user_id: user.id },
    orderBy: { created_at: "desc" },
  });

  if (!verificationCode)
    return res.status(400).json({ message: "Verification code not found" });

  if (verificationCode.used)
    return res.status(400).json({ message: "Verification code is used" });

  if (
    verificationCode.expires_at &&
    verificationCode.expires_at.getTime() < Date.now()
  ) {
    return res.status(400).json({ message: "Verification code expired" });
  }

  const isValid = await bcrypt.compare(code, verificationCode.code_hash);
  if (!isValid)
    return res.status(400).json({ message: "invalid verification code" });

  await prisma.$transaction([
    prisma.verification_code.update({
      where: { id: verificationCode.id },
      data: { used: true },
    }),
    prisma.user.update({
      where: { id: user.id },
      data: { verified: true },
    }),
  ]);

  const refreshToken = generateRefreshToken(user.id);
  const accessToken = generateAccessToken(user.id);

  const userAgent = req.headers["user-agent"] ?? null;
  const expiresAt = computeRefreshExpiry();

  await prisma.authSession.create({
    data: {
      user_id: user.id,
      refresh_token: refreshToken,
      user_agent: userAgent as string | null,
      expires_at: expiresAt,
    },
  });

  return res.status(201).json({
    user: {
      id: user.id,
      email: user.email,
      username: user.username,
      total_points: user.total_points,
    },
    accessToken,
    refreshToken,
  });
};

/**
 * POST /api/auth/refresh
 * body: { token }  OR you can accept token in Authorization header
 *
 * This function:
 *  - verifies refresh JWT signature
 *  - finds auth_session by refresh_token
 *  - checks expires_at
 *  - rotates refresh token (issues new refresh token, updates DB row)
 *  - returns new access + refresh tokens
 */
export const refresh = async (req: Request, res: Response) => {
  // Accept token in body.token OR in Authorization Bearer header
  const tokenFromBody = req.body?.token;
  const authHeader = req.headers.authorization;
  const token =
    tokenFromBody ||
    (authHeader?.startsWith("Bearer ") ? authHeader.split(" ")[1] : null);

  if (!token)
    return res.status(401).json({ message: "Refresh token required" });

  try {
    // verify signature first
    const payload = verifyRefreshToken(token);
    const userId = payload.userId;

    // find session by refresh token (ensures it exists and hasn't been revoked)
    const session = await prisma.authSession.findUnique({
      where: { refresh_token: token },
    });

    if (!session)
      return res
        .status(403)
        .json({ message: "Refresh token not found (revoked?)" });

    // check expiration
    if (session.expires_at && new Date(session.expires_at) < new Date()) {
      // delete expired session
      await prisma.authSession.delete({ where: { id: session.id } });
      return res.status(403).json({ message: "Refresh token expired" });
    }

    // rotate tokens
    const newAccessToken = generateAccessToken(userId);
    const newRefreshToken = generateRefreshToken(userId);
    const newExpiry = computeRefreshExpiry();

    // update this session row to the new token and new expiry
    await prisma.authSession.update({
      where: { id: session.id },
      data: {
        refresh_token: newRefreshToken,
        expires_at: newExpiry,
      },
    });

    return res.json({
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    });
  } catch (err) {
    // signature invalid or other error
    return res.status(403).json({ message: "Invalid refresh token" });
  }
};

/**
 * Logout
 * Used for handling the POST /api/auth/logout endpoint
 * @param req the express request object
 * @param res the express response object
 * @returns a json object with a basic message.
 */
export const logout = async (req: Request, res: Response) => {
  const token =
    req.body?.token ||
    (req.headers.authorization?.startsWith("Bearer ")
      ? req.headers.authorization.split(" ")[1]
      : null);
  if (!token)
    return res
      .status(400)
      .json({ message: "Refresh token required to logout" });

  // delete session(s) with that token
  await prisma.authSession.deleteMany({ where: { refresh_token: token } });

  return res.json({ message: "Logged out" });
};

/**
 * GET /api/auth/me
 * Protected endpoint using access token
 */
export const me = async (req: any, res: Response) => {
  const userId = req.userId;
  if (!userId) return res.status(401).json({ message: "Unauthorized" });

  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) return res.status(404).json({ message: "User not found" });

  return res.json({
    id: user.id,
    email: user.email,
    username: user.username,
    total_points: user.total_points,
  });
};

async function assignChallenges(user: Prisma.userGetPayload<{}>) {
  try {
    // Assigns the daily challenge (the one marked with title = 'Say Hello')
    const dailyChallenge = await prisma.challenge.findFirst({
      where: { title: "Say Hello" },
    });

    if (dailyChallenge) {
      await prisma.userChallenge.create({
        data: {
          user_id: user.id,
          challenge_id: dailyChallenge.id,
          overwritten_points: dailyChallenge.points,
          challenge_title: dailyChallenge.title,
          completed: false,
          type: ChallengeType.Daily,
        },
      });
    }

    // Assigns one random personal challenge
    const personalChallenge = await prisma.$queryRawUnsafe<
      { id: string; points: number; title: string }[]
    >(
      `SELECT id, points, title FROM challenge
       WHERE title <> 'Say Hello'
       ORDER BY random()
       LIMIT 1`
    );

    if (personalChallenge.length > 0) {
      const ch = personalChallenge[0]!;
      await prisma.userChallenge.create({
        data: {
          user_id: user.id,
          challenge_id: ch.id,
          overwritten_points: ch.points,
          challenge_title: ch.title,
          completed: false,
          type: ChallengeType.Personal,
        },
      });
    }

    // Assigns 4 random extra challenges (not 'Say Hello' or the personal one)
    await prisma.$executeRawUnsafe(`
      INSERT INTO user_challenge (user_id, challenge_id, challenge_points, challenge_title, completed, type)
      SELECT '${user.id}', ch.id, ch.points, ch.title, false, 'random'
      FROM challenge ch
      WHERE ch.title <> 'Say Hello'
        AND ch.id NOT IN (
          SELECT uc.challenge_id FROM user_challenge uc WHERE uc.user_id = '${user.id}'
        )
      ORDER BY random()
      LIMIT 4;
    `);
  } catch (err) {
    console.error("Error assigning challenges:", err);
  }
}
