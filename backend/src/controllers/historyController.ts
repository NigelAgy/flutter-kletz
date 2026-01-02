import { Request, Response } from "express";
import prisma from "../prisma";
import { addDays, endOfWeek, startOfWeek } from "date-fns";
import { ONE_WEEK } from "../constants/defualtValues";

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
export const getHistory = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;

  const dateQuery = req.query.date as string;
  const referenceDate = dateQuery ? new Date(dateQuery) : new Date();

  if (isNaN(referenceDate.valueOf())) {
    return res.status(400).json({ message: "Invalid date format" });
  }

  const weekStart = startOfWeek(referenceDate, { weekStartsOn: 1 });
  const weekEnd = endOfWeek(referenceDate, { weekStartsOn: 1 });

  try {
    const historyRows = await prisma.history.findMany({
      where: {
        user_id: userId,
        completed_at: {
          gte: weekStart,
          lte: weekEnd,
        },
      },
      select: {
        completed_at: true,
      },
    });

    const history = [];
    for (let i = 0; i < ONE_WEEK; i++) {
      const day = addDays(weekStart, i);

      const dayBeginning = new Date(day);
      dayBeginning.setHours(0, 0, 0, 0);

      const dayEnd = new Date(day);
      dayEnd.setHours(23, 59, 59, 999);

      const amountCompleted = historyRows.filter((row) => {
        if (!row.completed_at) return false; // skip nulls
        return row.completed_at >= dayBeginning && row.completed_at <= dayEnd;
      }).length;

      history.push({
        date: dayBeginning.toISOString().split("T")[0],
        amountCompleted,
      });
    }

    return res.json({ history });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: "Failed to fetch history" });
  }
};
