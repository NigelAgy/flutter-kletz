-- -----------------------
-- Seed data specifically for user 'sam' (samyfarahat2003@gmail.com)
-- -----------------------

-- Update user stats to be #2 on leaderboard (Emma is #1 with 2500, James is #3 with 2350)
-- Streak covers Jan 1, 2026 to May 5, 2026 (approx 125 days)
UPDATE "user" 
SET total_points = 2400, streak = 125 
WHERE email = 'samyfarahat2003@gmail.com';

-- -----------------------
-- Clear existing history for this user to ensure clean state for the streak
-- -----------------------
DELETE FROM history 
WHERE user_id = (SELECT id FROM "user" WHERE email = 'samyfarahat2003@gmail.com');

-- -----------------------
-- Generate history for every day from Jan 1 2026 to May 5 2026
-- This creates a continuous streak
-- -----------------------
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  d,
  c.points,
  5
FROM "user" u
CROSS JOIN generate_series(
  '2026-01-01 10:00:00'::timestamp, 
  '2026-05-05 10:00:00'::timestamp, 
  '1 day'
) AS d
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 1
) c
WHERE u.email = 'samyfarahat2003@gmail.com';
