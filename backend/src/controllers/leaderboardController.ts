import { Request, Response } from "express";
import prisma from "../prisma";
import { DEFAULT_LEADERBOARD_LIMIT } from "../constants/defualtValues";

/**
 * Returns a leaderboard of top users ranked by total_points.
 *
 * Endpoint: GET /api/challenges/leaderboard
 *
 * Accepts an optional query parameter ?limit= to control how many users are returned.
 * Defaults to DEFAULT_LEADERBOARD_LIMIT when not provided.
 *
 * @param {Request} req - Express request containing the authenticated userId and an optional limit query.
 * @param {Response} res - Express response object returning the sorted leaderboard data.
 */

export const getLeaderboard = async (req: Request, res: Response) => {
  const limit = Number(req.query.limit) || DEFAULT_LEADERBOARD_LIMIT;

  try {
    const leaderboard = await prisma.user.findMany({
      orderBy: {
        total_points: "desc",
      },
      take: limit,
      select: {
        id: true,
        username: true,
        total_points: true,
      },
    });

    return res.json({ leaderboard });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: "Failed to load leaderboard" });
  }
};
