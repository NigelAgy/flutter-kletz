import { Request, Response } from "express";
import prisma from "../prisma";

export const updateLocation = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;

  // Validating the payload fields and if user id from body equals the authenticated user id
  const {
    user_id,
    geom: { lat, lon },
    is_discoverable,
  } = req.body;

  if (typeof user_id !== "string") {
    return res.status(400).json({ message: "invalid user_id" });
  }

  if (typeof lat !== "number" || typeof lon !== "number") {
    return res.status(400).json({ message: "invalid latitude or longitude" });
  }

  if (typeof is_discoverable !== "boolean") {
    return res.status(400).json({ message: "is_discoverable must be boolean" });
  }

  if (userId !== user_id)
    return res
      .status(400)
      .json({ message: "user id does not match to the authenticated user id" });

  try {
    await prisma.$executeRaw`
      INSERT INTO user_location (user_id, geom, is_discoverable)
      VALUES (
        ${userId}::uuid,  -- cast here
        ST_SetSRID(ST_MakePoint(${lon}, ${lat}), 4326)::geography,
        ${is_discoverable}
      )
      ON CONFLICT (user_id)
      DO UPDATE SET
        geom = EXCLUDED.geom,
        is_discoverable = EXCLUDED.is_discoverable
    `;

    return res.status(200).json({ success: true, message: "Location updated" });
  } catch (error) {
    console.error("Failed to update location:", error);
    return res
      .status(500)
      .json({ success: false, message: "Failed to update location" });
  }
};
