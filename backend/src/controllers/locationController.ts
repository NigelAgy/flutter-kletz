import { Request, Response } from 'express';
import prisma from '../prisma';

export const updateLocation = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;

  // Validating the payload fields and if user id from body equals the authenticated user id
  const {
    user_id,
    geom: { lat, lon },
    is_discoverable,
  } = req.body;

  if (typeof user_id !== 'string') {
    return res.status(400).json({ message: 'invalid user_id' });
  }

  if (typeof lat !== 'number' || typeof lon !== 'number') {
    return res.status(400).json({ message: 'invalid latitude or longitude' });
  }

  if (typeof is_discoverable !== 'boolean') {
    return res.status(400).json({ message: 'is_discoverable must be boolean' });
  }

  if (userId !== user_id)
    return res
      .status(400)
      .json({ message: 'user id does not match to the authenticated user id' });

  try {
    // Use raw SQL for PostGIS geography type - upsert with ON CONFLICT
    await prisma.$executeRaw`
      INSERT INTO user_location (user_id, geom, is_discoverable)
      VALUES (
        ${userId}::uuid,
        ST_SetSRID(ST_MakePoint(${lon}, ${lat}), 4326)::geography,
        ${is_discoverable}
      )
      ON CONFLICT (user_id) 
      DO UPDATE SET 
        geom = ST_SetSRID(ST_MakePoint(${lon}, ${lat}), 4326)::geography,
        is_discoverable = ${is_discoverable}
    `;

    return res.status(200).json({ success: true, message: 'Location updated' });
  } catch (error) {
    console.error('Failed to update location:', error);
    return res
      .status(500)
      .json({ success: false, message: 'Failed to update location' });
  }
};

export const getNearbyUsers = async (req: Request, res: Response) => {
  // @ts-ignore
  const { userId } = req;

  const userIdQuery = req.query.user_id as string;

  if (!userIdQuery)
    return res.status(400).json({ message: 'user_id parameter is required' });

  if (userId !== userIdQuery)
    return res
      .status(400)
      .json({ message: 'user id does not match the authenticated user id' });

  try {
    // Use raw SQL for PostGIS distance calculation
    const nearbyUsers = await prisma.$queryRaw<
      Array<{
        user_id: string;
        username: string;
        lat: number;
        lon: number;
        distance_meters: number;
      }>
    >`
      SELECT 
        ul.user_id,
        u.username,
        ST_Y(ul.geom::geometry) as lat,
        ST_X(ul.geom::geometry) as lon,
        ST_Distance(ul.geom, requester.geom) as distance_meters
      FROM user_location ul
      JOIN "user" u ON ul.user_id = u.id
      JOIN user_location requester ON requester.user_id = ${userId}::uuid
      WHERE ul.user_id != ${userId}::uuid
        AND ul.is_discoverable = true
      ORDER BY ST_Distance(ul.geom, requester.geom)
      LIMIT 10
    `;

    if (nearbyUsers.length === 0) {
      return res.status(404).json({
        message: 'No nearby users found. Try again later.',
        users: [],
      });
    }

    // Format the response
    const users = nearbyUsers.map((u) => ({
      user_id: u.user_id,
      username: u.username,
      geom: { lat: u.lat, lon: u.lon },
    }));

    return res.json({ users });
  } catch (error) {
    console.error('Failed to fetch nearby users:', error);
    return res.status(500).json({ message: 'Failed to fetch nearby users' });
  }
};
