-- -----------------------
-- Seed data specifically for user 'sam' (samyfarahat2003@gmail.com)
-- -----------------------

-- Update user stats
UPDATE "user" 
SET total_points = 1580, streak = 21 
WHERE email = 'samyfarahat2003@gmail.com';

-- -----------------------
-- History entries for the current week for 'sam'
-- -----------------------

-- Monday: 2 challenges
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '0 days' + INTERVAL '10 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Say Hello';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '0 days' + INTERVAL '15 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Compliment Outfit';

-- Tuesday: 4 challenges
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '9 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Weather Chat';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '12 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Coffee Preference';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '16 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Local Recommendation';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '19 hours',
  c.points,
  3
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Weekend Plans';

-- Wednesday: 1 challenge
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 days' + INTERVAL '11 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Travel Dreams';

-- Thursday: 3 challenges
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '3 days' + INTERVAL '8 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Recent Movie';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '3 days' + INTERVAL '13 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Dream Job';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '3 days' + INTERVAL '18 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Book Recommendation';

-- Friday: 2 challenges
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '10 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Hidden Talent';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '15 hours',
  c.points,
  3
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Music Genre';

-- Saturday: 5 challenges (weekend warrior)
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '9 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Favorite Season';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '11 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Local Recommendation';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '14 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Best Advice';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '17 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Life Highlight';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '20 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Say Hello';

-- Sunday: 1 challenge
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '6 days' + INTERVAL '11 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.email = 'samyfarahat2003@gmail.com' AND c.title = 'Weather Chat';

-- -----------------------
-- Previous weeks history for 'sam' (for calendar view)
-- -----------------------

-- Last week
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 20
) c
WHERE u.email = 'samyfarahat2003@gmail.com';

-- 2 weeks ago
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 14
) c
WHERE u.email = 'samyfarahat2003@gmail.com';

-- 3 weeks ago
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 18
) c
WHERE u.email = 'samyfarahat2003@gmail.com';

-- 4 weeks ago
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 10
) c
WHERE u.email = 'samyfarahat2003@gmail.com';
