import { Request, Response } from "express";
import prisma from "../prisma";
import { DEFAULT_LEADERBOARD_LIMIT } from "../constants/defualtValues";

export const getLeaderboard = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;
  const limit = req.query.limit || DEFAULT_LEADERBOARD_LIMIT;
};
