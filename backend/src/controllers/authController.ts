import { Request, Response } from 'express';
import { Prisma } from '../generated/prisma/client';
import {
  assignInitialChallenges,
  sendUserVerificationCode,
} from '../services/authService';
import prisma from '../prisma';
import crypto from 'crypto';
import {
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
} from '../utils/tokenUtils';
import { ENV } from '../config/env';
import { ChallengeType } from '../constants/databaseConstants';
import {
  MINIMUM_AGE,
  VERIFICATION_CODE_EXPIRES_AT,
} from '../constants/defualtValues';
import bcrypt from 'bcrypt';
import { generateVerificationCode } from '../utils/emailServiceUtils';
import { sendVerificationEmail } from '../services/emailService';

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
  // Validation of request data.
  const { email, username, birthdate } = req.body;
  if (!email || !username || !birthdate)
    return res
      .status(400)
      .json({ message: 'email, username or birthdate is missing' });

  const birthdateObject = new Date(birthdate);
  if (isNaN(birthdateObject.valueOf())) {
    return res.status(400).json({
      message: 'Invalid birthdate format',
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
      .json({ message: 'User with this email already exists' });
  }

  // Creation, verification code db actions and sending email.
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

  const saltRounds = 10;
  const code = generateVerificationCode();
  const codeHash = await bcrypt.hash(code, saltRounds);

  const verificationCode = await prisma.verification_code.create({
    data: {
      user_id: user.id,
      code_hash: codeHash,
      expires_at: VERIFICATION_CODE_EXPIRES_AT(),
      used: false,
      user_agent: req.headers['user-agent'] || null,
    },
  });

  const sentSuccessful = await sendVerificationEmail(emailNormalized, code);
  if (!sentSuccessful)
    return res.status(500).json({
      message: 'Failed to sent verification email',
    });

  return res.status(200).json({
    verificationSent: true,
    expires_at: verificationCode.expires_at,
  });
};

/**
 * Resends a verification code to the user.
 *
 * Endpoint: POST /api/auth/resend-code
 *
 * @param {Request} req - Express request object.
 * @param {Response} res - Express response object.
 */
export const resendVerificationCode = async (req: Request, res: Response) => {
  const { email } = req.body;
  if (!email) return res.status(400).json({ message: 'email required' });

  const emailNormalized = String(email).trim().toLowerCase();
  const user = await prisma.user.findUnique({
    where: { email: emailNormalized },
  });

  if (!user) return res.status(404).json({ message: 'User not found' });

  // Send verification code (true for isResend)
  const { sentSuccessful } = await sendUserVerificationCode(
    user,
    req.headers['user-agent'] || null,
    true
  );

  if (!sentSuccessful)
    return res.status(500).json({
      message: 'Failed to sent verification email',
    });

  return res.status(200).json({
    message: 'Verification code resent',
  });
};

/**
 * Handles user login
 *
 * Endpoint: POST /api/auth/login
 *
 * @param {Request} req - Express request object for incoming request details.
 * @param {Response} res - Express response object for sending back HTTP response.
 *
 * @returns {Promise<Response>} The response object with status and user data.
 */
export const login = async (req: Request, res: Response) => {
  // Verification if user exists and is verified.
  const { email } = req.body;
  if (!email) return res.status(400).json({ message: 'email required' });

  const emailNormalized = String(email).trim().toLowerCase();
  const user = await prisma.user.findUnique({
    where: { email: emailNormalized },
  });

  if (!user) return res.status(404).json({ message: 'User not found' });
  if (!user.verified)
    return res.status(400).json({ message: 'User is not verified' });

  // Creation and sending of verification code.
  const saltRounds = 10;
  const code = generateVerificationCode();
  const codeHash = await bcrypt.hash(code, saltRounds);

  const verificationCode = await prisma.verification_code.create({
    data: {
      user_id: user.id,
      code_hash: codeHash,
      expires_at: VERIFICATION_CODE_EXPIRES_AT(),
      used: false,
      user_agent: req.headers['user-agent'] || null,
    },
  });

  const sentSuccessful = await sendVerificationEmail(emailNormalized, code);
  if (!sentSuccessful)
    return res.status(500).json({
      message: 'Failed to sent verification email',
    });

  return res.status(200).json({
    verificationSent: true,
    expires_at: verificationCode.expires_at,
  });
};

/**
 * Verifies a user's email using a verification code and, if valid, marks the user as verified,
 * assigns initial challenges if applicable, and returns authentication tokens.
 *
 * Endpoint: POST /api/auth/verify-code
 *
 * @param {Request} req - Express request object containing email and code.
 * @param {Response} res - Express response object for sending back HTTP response.
 *
 * @returns {Promise<Response>} The response object containing status, user info, and tokens.
 */
export const verifyCode = async (req: Request, res: Response) => {
  // Checking if user and according verification code exists/is valid or not.
  const { email, code } = req.body;
  if (!email || !code)
    return res
      .status(400)
      .json({ message: 'email or verification is missing.' });

  const emailNormalized = String(email).trim().toLowerCase();

  const user = await prisma.user.findUnique({
    where: { email: emailNormalized },
  });
  if (!user) return res.status(400).json({ message: 'user not found' });

  const verificationCode = await prisma.verification_code.findFirst({
    where: { user_id: user.id },
    orderBy: { created_at: 'desc' },
  });

  if (!verificationCode)
    return res.status(400).json({ message: 'Verification code not found' });

  if (verificationCode.used)
    return res.status(400).json({ message: 'Verification code is used' });

  if (
    verificationCode.expires_at &&
    verificationCode.expires_at.getTime() < Date.now()
  ) {
    return res.status(400).json({ message: 'Verification code expired' });
  }

  const isValid = await bcrypt.compare(code, verificationCode.code_hash);
  if (!isValid)
    return res.status(400).json({ message: 'invalid verification code' });

  // Updating db user to verified and code used.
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

  const alreadyHasChallenges = await prisma.userChallenge.count({
    where: { user_id: user.id },
  });

  if (alreadyHasChallenges === 0) {
    await assignInitialChallenges(user);
  }

  // Token assignment.
  const refreshToken = generateRefreshToken(user.id);
  const accessToken = generateAccessToken(user.id);

  const userAgent = req.headers['user-agent'] ?? null;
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
 * Rotates a refresh token and returns new access and refresh tokens.
 *
 * Endpoint: POST /api/auth/refresh
 *
 * @param {Request} req - Express request object containing the refresh token.
 * @param {Response} res - Express response object for sending back new tokens.
 */
export const refresh = async (req: Request, res: Response) => {
  // Check if token exists and if is still valid.
  const tokenFromBody = req.body?.token;
  const authHeader = req.headers.authorization;
  const token =
    tokenFromBody ||
    (authHeader?.startsWith('Bearer ') ? authHeader.split(' ')[1] : null);

  if (!token)
    return res.status(401).json({ message: 'Refresh token required' });

  try {
    const payload = verifyRefreshToken(token);
    const userId = payload.userId;

    const session = await prisma.authSession.findUnique({
      where: { refresh_token: token },
    });

    if (!session)
      return res
        .status(403)
        .json({ message: 'Refresh token not found (revoked?)' });

    if (session.expires_at && new Date(session.expires_at) < new Date()) {
      await prisma.authSession.delete({ where: { id: session.id } });
      return res.status(403).json({ message: 'Refresh token expired' });
    }

    // Token rotation strategy:
    // Only rotate refresh token if it expires in less than 7 days.
    // Otherwise, just return a new access token and the same refresh token.
    const nowUnix = Math.floor(Date.now() / 1000);
    const sevenDaysInSeconds = 7 * 24 * 60 * 60;
    const expiresIn = (payload.exp || 0) - nowUnix;

    const newAccessToken = generateAccessToken(userId);
    let newRefreshToken = token;

    if (expiresIn < sevenDaysInSeconds) {
      newRefreshToken = generateRefreshToken(userId);
      const newExpiry = computeRefreshExpiry();

      await prisma.authSession.update({
        where: { id: session.id },
        data: {
          refresh_token: newRefreshToken,
          expires_at: newExpiry,
        },
      });
    }

    return res.json({
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    });
  } catch (err) {
    return res.status(403).json({ message: 'Invalid refresh token' });
  }
};

/**
 * Handles user logout and invalidates the current session.
 *
 * Endpoint: POST /api/auth/logout
 *
 * @param {Request} req - Express request object.
 * @param {Response} res - Express response object.
 */
export const logout = async (req: Request, res: Response) => {
  const token =
    req.body?.token ||
    (req.headers.authorization?.startsWith('Bearer ')
      ? req.headers.authorization.split(' ')[1]
      : null);
  if (!token)
    return res
      .status(400)
      .json({ message: 'Refresh token required to logout' });

  await prisma.authSession.deleteMany({ where: { refresh_token: token } });

  return res.json({ message: 'Logged out' });
};

/**
 * Returns the current user's information based on the access token.
 *
 * Endpoint: GET /api/auth/me
 *
 * @param {Request} req - Express request object with authenticated user ID.
 * @param {Response} res - Express response object for sending back user info.
 */
export const me = async (req: any, res: Response) => {
  const userId = req.userId;
  if (!userId) return res.status(401).json({ message: 'Unauthorized' });

  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) return res.status(404).json({ message: 'User not found' });

  return res.json({
    id: user.id,
    email: user.email,
    username: user.username,
    total_points: user.total_points,
  });
};

/**
 * Helper to compute expiry time for refresh session (Date).
 */
function computeRefreshExpiry() {
  // parse REFRESH_TOKEN_EXPIRES_IN roughly; for simplicity use 30 days if env uses "30d"
  // We'll set server-side expiry consistently: Date.now + 30 days
  // If you want exact parsing, use ms or dayjs packages.
  const days = ENV.REFRESH_TOKEN_EXPIRES_IN.includes('d')
    ? Number(ENV.REFRESH_TOKEN_EXPIRES_IN.replace(/\D/g, '')) || 30
    : 30;
  const expiresAt = new Date(Date.now() + days * 24 * 60 * 60 * 1000);
  return expiresAt;
}
