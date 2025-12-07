import { Request, Response } from "express";
import prisma from "../prisma";
import { ChallengeType } from "../constants/databaseConstants";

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
  const challenges = await getUserChallengesByType(
    userId,
    ChallengeType.Personal
  );
  if (challenges.length === 0)
    return res.status(404).json({ message: "Personal challenges not found" });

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
  const challenges = await getUserChallengesByType(userId, ChallengeType.Daily);
  if (challenges.length === 0)
    return res.status(404).json({ message: "Daily challenge not found" });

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
  const challenges = await getUserChallengesByType(userId, ChallengeType.Extra);
  if (challenges.length === 0)
    return res.status(404).json({ message: "No extra challenges found" });

  return res.json(challenges);
};

export const completeChallenge = async (req: Request, res: Response) => {
  const challengeId = req.params.challengeId;
  // Doing this now, I notice that sending the user_challenge id in the get req is a better way to handle this.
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
