import { Request, Response } from "express";
import prisma from "../prisma";
import { ChallengeType } from "../constants/databaseConstants";

export const personal = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  const challenges = await getUserChallengesByType(
    userId,
    ChallengeType.Personal
  );
  if (challenges.length === 0)
    return res.status(404).json({ message: "Personal challenge not found" });
  console.log(challenges[0]);
  return res.json(challenges[0]); // only one expected
};

export const daily = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  const challenges = await getUserChallengesByType(userId, ChallengeType.Daily);
  if (challenges.length === 0)
    return res.status(404).json({ message: "Daily challenge not found" });
  return res.json(challenges[0]); // only one expected
};

export const random = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  const challenges = await getUserChallengesByType(userId, ChallengeType.Extra);
  if (challenges.length === 0)
    return res.status(404).json({ message: "No extra challenges found" });
  console.log(challenges);
  return res.json(challenges); // 4 expected
};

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
    id: uc.challenge.id,
    title: uc.challenge.title,
    description: uc.challenge.description,
    points: uc.challenge.points,
    difficulty: uc.challenge.difficulty,
    category: uc.challenge.category,
  }));
}
