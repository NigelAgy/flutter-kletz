import { Request, Response } from 'express';
import prisma from '../prisma';
import { ChallengeType } from '../constants/databaseConstants';
import { assignInitialChallenges } from '../services/authService';

/**
 * Returns all personal challenges for the authenticated user.
 *
 * Endpoint: GET /api/challenges/personal
 *
 * @param {Request} req - Express request containing the authenticated userId.
 * @param {Response} res - Express response object returning the challenges.
 */
export const personal = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  let challenges = await getUserChallengesByType(
    userId,
    ChallengeType.Personal
  );

  if (challenges.length === 0) {
    // Lazy load challenges if none exist for this user
    try {
      const user = await prisma.user.findUnique({ where: { id: userId } });
      if (user) {
        const assigned = await assignInitialChallenges(user);
        if (assigned) {
          // Refetch after assignment
          challenges = await getUserChallengesByType(
            userId,
            ChallengeType.Personal
          );
        } else {
          console.error(
            `Failed to assign initial challenges for user ${userId}`
          );
        }
      }
    } catch (error) {
      console.error(
        `Error assigning initial challenges for user ${userId}:`,
        error
      );
    }
  }

  if (challenges.length === 0)
    return res.status(404).json({ message: 'Personal challenges not found' });

  return res.json(challenges);
};

/**
 * Returns the user's daily challenge.
 *
 * Endpoint: GET /api/challenges/daily
 *
 * @param {Request} req - Express request containing the authenticated userId.
 * @param {Response} res - Express response object returning the challenge.
 */
export const daily = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  let challenges = await getUserChallengesByType(userId, ChallengeType.Daily);

  if (challenges.length === 0) {
    // Lazy load challenges if none exist for this user
    try {
      const user = await prisma.user.findUnique({ where: { id: userId } });
      if (user) {
        const assigned = await assignInitialChallenges(user);
        if (assigned) {
          // Refetch after assignment
          challenges = await getUserChallengesByType(
            userId,
            ChallengeType.Daily
          );
        } else {
          console.error(
            `Failed to assign initial challenges for user ${userId}`
          );
        }
      }
    } catch (error) {
      console.error(
        `Error assigning initial challenges for user ${userId}:`,
        error
      );
    }
  }

  if (challenges.length === 0)
    return res.status(404).json({ message: 'Daily challenge not found' });

  return res.json(challenges[0]);
};

/**
 * Returns all extra challenges for the authenticated user.
 *
 * Endpoint: GET /api/challenges/random
 *
 * @param {Request} req - Express request containing the authenticated userId.
 * @param {Response} res - Express response object returning the challenges.
 */
export const random = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  let challenges = await getUserChallengesByType(userId, ChallengeType.Extra);

  if (challenges.length === 0) {
    // Lazy load challenges if none exist for this user
    try {
      const user = await prisma.user.findUnique({ where: { id: userId } });
      if (user) {
        const assigned = await assignInitialChallenges(user);
        if (assigned) {
          // Refetch after assignment
          challenges = await getUserChallengesByType(
            userId,
            ChallengeType.Extra
          );
        } else {
          console.error(
            `Failed to assign initial challenges for user ${userId}`
          );
        }
      }
    } catch (error) {
      console.error(
        `Error assigning initial challenges for user ${userId}:`,
        error
      );
    }
  }

  if (challenges.length === 0)
    return res.status(404).json({ message: 'No extra challenges found' });

  return res.json(challenges);
};

/**
 * Updates the user_challenge status to true and inserts a new row in the history table.
 *
 * Endpoint: POST /api/challenges/:userChallengeId/complete
 *
 * @param {Request} req - Express request containing the authenticated userId.
 * @param {Response} res - Express response object returning information about the actions.
 */
export const completeChallenge = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  // Checking if userChallengeId exists, is valid and couples back to correct user.
  const userChallengeId = req.params.userChallengeId;
  if (!userChallengeId)
    return res.status(400).json({
      message: 'User challenge id must exist as route parameter',
    });

  const userChallenge = await prisma.userChallenge.findUnique({
    where: { id: userChallengeId },
  });

  if (!userChallenge)
    return res.status(404).json({
      message: 'Could not find user challenge row',
    });

  if (userChallenge.user_id !== userId) {
    return res
      .status(403)
      .json({ message: 'Not authorized to complete this challenge' });
  }

  // Updating the userChallenge and user table and inserting a new row into history table.
  try {
    await prisma.$transaction([
      prisma.userChallenge.update({
        where: { id: userChallengeId },
        data: { completed: true },
      }),
      prisma.history.create({
        data: {
          user_id: userId,
          challenge_id: userChallenge.challenge_id,
          type: userChallenge.type,
          completed_at: new Date(),
          points: userChallenge.overwritten_points || 0,
          rating: null, // for now null, will communicate with nigel to add like a rating popup before submitting
        },
      }),
      prisma.user.update({
        where: { id: userChallenge.user_id },
        data: {
          total_points: {
            increment: userChallenge.overwritten_points || 0,
          },
        },
      }),
    ]);

    return res.status(200).json({ success: true });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Failed to complete challenge' });
  }
};

/**
 * Fetches all user challenges of a specific type.
 *
 * @param {string} userId - The ID of the user.
 * @param {string} type - The type of challenges to fetch.
 * @returns {Promise<Array>} Array of challenges with their details and completion status.
 */
async function getUserChallengesByType(userId: string, type: string) {
  const challenges = await prisma.userChallenge.findMany({
    where: {
      user_id: userId,
      type,
    },
    include: {
      challenge: true,
    },
  });

  if (!challenges || challenges.length === 0) return [];

  return challenges.map((uc) => ({
    userChallengeId: uc.id,
    challengeId: uc.challenge.id,
    title: uc.challenge.title,
    description: uc.challenge.description,
    points: uc.overwritten_points,
    difficulty: uc.challenge.difficulty,
    category: uc.challenge.category,
    completed: uc.completed,
    deadline: uc.deadline,
  }));
}
