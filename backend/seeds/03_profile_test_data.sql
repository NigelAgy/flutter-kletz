-- -----------------------
-- Seed for Profile Screen Testing
-- Creates many users with points/streak for leaderboard
-- and history entries for chart/calendar
-- -----------------------

-- -----------------------
-- Additional users for leaderboard testing (25 users)
-- -----------------------
INSERT INTO "user" (username, email, total_points, streak, verified, created_at)
VALUES
  ('emma_champion', 'emma@example.com', 2500, 45, true, NOW() - INTERVAL '6 months'),
  ('james_pro', 'james@example.com', 2350, 38, true, NOW() - INTERVAL '5 months'),
  ('sophia_star', 'sophia@example.com', 2100, 42, true, NOW() - INTERVAL '4 months'),
  ('oliver_master', 'oliver@example.com', 1950, 35, true, NOW() - INTERVAL '5 months'),
  ('ava_queen', 'ava@example.com', 1800, 31, true, NOW() - INTERVAL '3 months'),
  ('liam_king', 'liam@example.com', 1650, 28, true, NOW() - INTERVAL '4 months'),
  ('mia_ninja', 'mia@example.com', 1500, 25, true, NOW() - INTERVAL '2 months'),
  ('noah_warrior', 'noah@example.com', 1400, 22, true, NOW() - INTERVAL '3 months'),
  ('isabella_hero', 'isabella@example.com', 1300, 20, true, NOW() - INTERVAL '2 months'),
  ('ethan_legend', 'ethan@example.com', 1200, 18, true, NOW() - INTERVAL '2 months'),
  ('charlotte_ace', 'charlotte@example.com', 1100, 16, true, NOW() - INTERVAL '1 month'),
  ('lucas_boss', 'lucas@example.com', 1000, 14, true, NOW() - INTERVAL '1 month'),
  ('amelia_spark', 'amelia@example.com', 950, 12, true, NOW() - INTERVAL '1 month'),
  ('mason_flash', 'mason@example.com', 900, 11, true, NOW() - INTERVAL '3 weeks'),
  ('harper_blaze', 'harper@example.com', 850, 10, true, NOW() - INTERVAL '3 weeks'),
  ('logan_storm', 'logan@example.com', 800, 9, true, NOW() - INTERVAL '2 weeks'),
  ('evelyn_wave', 'evelyn@example.com', 750, 8, true, NOW() - INTERVAL '2 weeks'),
  ('aiden_thunder', 'aiden@example.com', 700, 7, true, NOW() - INTERVAL '2 weeks'),
  ('aria_sunset', 'aria@example.com', 650, 6, true, NOW() - INTERVAL '1 week'),
  ('sebastian_moon', 'sebastian@example.com', 600, 5, true, NOW() - INTERVAL '1 week'),
  ('scarlett_dawn', 'scarlett@example.com', 550, 4, true, NOW() - INTERVAL '5 days'),
  ('jack_river', 'jack@example.com', 500, 3, true, NOW() - INTERVAL '4 days'),
  ('chloe_sky', 'chloe@example.com', 450, 2, true, NOW() - INTERVAL '3 days'),
  ('benjamin_forest', 'benjamin@example.com', 400, 1, true, NOW() - INTERVAL '2 days'),
  ('zoey_meadow', 'zoey@example.com', 350, 0, true, NOW() - INTERVAL '1 day');

-- Update existing alice user to have meaningful stats
UPDATE "user" SET total_points = 1250, streak = 15 WHERE username = 'alice';
UPDATE "user" SET total_points = 980, streak = 8 WHERE username = 'bob';
UPDATE "user" SET total_points = 720, streak = 5 WHERE username = 'carol';
UPDATE "user" SET total_points = 450, streak = 2 WHERE username = 'dave';

-- -----------------------
-- History entries for the current week (for alice user)
-- This will populate the challenge chart and calendar
-- -----------------------

-- Get alice's user_id and create history entries for the current week
-- Monday: 3 challenges completed
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '0 days' + INTERVAL '9 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Say Hello';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '0 days' + INTERVAL '14 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Compliment Outfit';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '0 days' + INTERVAL '18 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Weekend Plans';

-- Tuesday: 2 challenges completed
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '10 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Weather Chat';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 days' + INTERVAL '16 hours',
  c.points,
  3
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Local Recommendation';

-- Wednesday: 4 challenges completed (busy day!)
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 days' + INTERVAL '8 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Coffee Preference';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 days' + INTERVAL '12 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Travel Dreams';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 days' + INTERVAL '15 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Recent Movie';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 days' + INTERVAL '20 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Music Genre';

-- Thursday: 1 challenge completed (light day)
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '3 days' + INTERVAL '11 hours',
  c.points,
  3
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Favorite Season';

-- Friday: 5 challenges completed (great day!)
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '7 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Dream Job';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '10 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Book Recommendation';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '14 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Hidden Talent';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '17 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Best Advice';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 days' + INTERVAL '21 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Life Highlight';

-- Saturday: 2 challenges completed
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '12 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Say Hello';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 days' + INTERVAL '16 hours',
  c.points,
  3
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Weekend Plans';

-- Sunday: 3 challenges completed
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'daily',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '6 days' + INTERVAL '10 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Weather Chat';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'personal',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '6 days' + INTERVAL '14 hours',
  c.points,
  4
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Compliment Outfit';

INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  'random',
  DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '6 days' + INTERVAL '19 hours',
  c.points,
  5
FROM "user" u, challenge c
WHERE u.username = 'alice' AND c.title = 'Local Recommendation';

-- -----------------------
-- History for other users (to make leaderboard more realistic)
-- -----------------------

-- Emma (top user) - lots of history
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 20
) c
WHERE u.username = 'emma_champion';

-- James (second place) - good amount of history
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 15
) c
WHERE u.username = 'james_pro';

-- Sophia - decent history
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 12
) c
WHERE u.username = 'sophia_star';

-- Bob - some history
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 8
) c
WHERE u.username = 'bob';

-- Carol - some history  
INSERT INTO history (user_id, challenge_id, type, completed_at, points, rating)
SELECT 
  u.id,
  c.id,
  CASE (random() * 2)::int WHEN 0 THEN 'daily' WHEN 1 THEN 'personal' ELSE 'random' END,
  DATE_TRUNC('week', CURRENT_DATE) + (INTERVAL '1 day' * (random() * 6)::int) + (INTERVAL '1 hour' * (8 + random() * 12)::int),
  c.points,
  (3 + random() * 2)::int
FROM "user" u
CROSS JOIN LATERAL (
  SELECT id, points FROM challenge ORDER BY random() LIMIT 5
) c
WHERE u.username = 'carol';

-- -----------------------
-- Previous weeks history for alice (for calendar view)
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
  SELECT id, points FROM challenge ORDER BY random() LIMIT 18
) c
WHERE u.username = 'alice';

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
  SELECT id, points FROM challenge ORDER BY random() LIMIT 15
) c
WHERE u.username = 'alice';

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
  SELECT id, points FROM challenge ORDER BY random() LIMIT 12
) c
WHERE u.username = 'alice';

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
WHERE u.username = 'alice';
