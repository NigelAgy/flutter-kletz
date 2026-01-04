import { Prisma } from '../generated/prisma/client';
import prisma from '../prisma';
import { ChallengeType } from '../constants/databaseConstants';
import bcrypt from 'bcrypt';
import { generateVerificationCode } from '../utils/emailServiceUtils';
import { sendVerificationEmail } from './emailService';
import { VERIFICATION_CODE_EXPIRES_AT } from '../constants/defualtValues';

/**
 * Assigns initial challenges (daily, weekly, extra) to a new user.
 *
 * @param {Prisma.userGetPayload<{}>} user - The user to assign challenges to.
 * @returns {Promise<boolean>} Returns true if challenges were assigned successfully.
 */
export async function assignInitialChallenges(
  user: Prisma.userGetPayload<{}>
): Promise<boolean> {
  // Assign daily challenge.
  const dailyChallenge = await prisma.daily_challenge_state.findFirst({});

  if (!dailyChallenge) return false;

  const dailyChallengeTitleObj = await prisma.challenge.findFirst({
    where: { id: dailyChallenge.challenge_id },
    select: { title: true },
  });
  if (!dailyChallengeTitleObj) return false;

  await prisma.userChallenge.create({
    data: {
      user_id: user.id,
      challenge_id: dailyChallenge.challenge_id,
      overwritten_points: dailyChallenge.overwritten_points,
      challenge_title: dailyChallengeTitleObj.title,
      completed: false,
      type: ChallengeType.Daily,
    },
  });

  // Assign personal/weekly challenges.
  const availableChallenges = await prisma.challenge.findMany({
    where: {
      id: { not: dailyChallenge.challenge_id },
    },
  });

  if (availableChallenges.length < 4) return false;

  const randomOrder = availableChallenges.sort(() => Math.random() - 0.5);
  const weeklyChallenges = randomOrder.slice(0, 4);

  for (const ch of weeklyChallenges) {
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

  // Assign all/extra challenges.
  const allChallenges = await prisma.challenge.findMany({
    select: { id: true, title: true, points: true },
  });

  await prisma.userChallenge.createMany({
    data: allChallenges.map((ch) => ({
      user_id: user.id,
      challenge_id: ch.id,
      overwritten_points: ch.points,
      challenge_title: ch.title,
      completed: false,
      type: ChallengeType.Extra,
    })),
  });

  return true;
}

/**
 * Generates a verification code, logs it, saves it to the database, and sends it via email.
 *
 * @param {Prisma.userGetPayload<{}>} user - The user to send the code to.
 * @param {string | null} userAgent - The user agent string from the request.
 * @returns {Promise<{verificationCode: any, sentSuccessful: boolean}>}
 */
export async function sendUserVerificationCode(
  user: Prisma.userGetPayload<{}>,
  userAgent: string | null,
  isResend: boolean = false
) {
  if (!user.email) {
    console.error(
      `[AuthService] Verification code for user ${user.id} failed: No email`
    );
    return { verificationCode: null, sentSuccessful: false };
  }

  const saltRounds = 10;
  const code = generateVerificationCode();
  const codeHash = await bcrypt.hash(code, saltRounds);

  // Logger for the email codes
  if (isResend) {
    console.log('======= RESEND VERIFICATION CODE =======');
    console.log(`[AuthService] Verification code for ${user.email}: ${code}`);
    console.log('========================================');
  } else {
    console.log(`[AuthService] Verification code for ${user.email}: ${code}`);
  }

  const verificationCode = await prisma.verification_code.create({
    data: {
      user_id: user.id,
      code_hash: codeHash,
      expires_at: VERIFICATION_CODE_EXPIRES_AT(),
      used: false,
      user_agent: userAgent,
    },
  });

  const sentSuccessful = await sendVerificationEmail(user.email, code);

  return { verificationCode, sentSuccessful };
}
