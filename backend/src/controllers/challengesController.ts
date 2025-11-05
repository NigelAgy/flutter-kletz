import { Request, Response } from "express";
import prisma from "../prisma";
import { ChallengeType } from "../constants/databaseConstants";

export const personal = async (req: Request, res: Response) => {
  // userId comes from the verifyAuth middleware
  // @ts-ignore
  const { userId } = req;
  const challenge = await prisma.userChallenge.findFirst({
    where: {
      user_id: userId,
      type: ChallengeType.Personal,
    },
    include: {
      challenge: true,
    },
  });

  if (!challenge)
    return res.status(404).json({ message: "Challenge not found" });

  return res.json({
    id: challenge.challenge.id,
    title: challenge.challenge.title,
    description: challenge.challenge.description,
    points: challenge.challenge.points,
    difficulty: challenge.challenge.difficulty,
    category: challenge.challenge.category,
  });
};

export const extra = async (req: Request, res: Response) => {};

export const daily = async (req: Request, res: Response) => {};
