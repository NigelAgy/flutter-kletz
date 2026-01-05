-- -----------------------
-- Seed challenges (15) - Focused on Small Talk
-- -----------------------
INSERT INTO challenge (title, description, points, difficulty, category)
VALUES
  ('Say Hello', 'Greet someone in your inner circle', 2, 'easy', 'inner circle'),
  ('Weather Chat', 'Comment on the weather to a stranger', 2, 'easy', 'strangers'),
  ('Weekend Plans', 'Ask someone about their weekend plans', 2, 'easy', 'outer circle'),
  ('Compliment Outfit', 'Compliment something someone is wearing', 2, 'easy', 'strangers'),
  ('Coffee Preference', 'Ask if they prefer coffee or tea', 5, 'medium', 'inner circle'),
  ('Local Recommendation', 'Ask for a cafe or restaurant recommendation', 5, 'medium', 'strangers'),
  ('Travel Dreams', 'Ask about a place they want to visit', 5, 'medium', 'outer circle'),
  ('Recent Movie', 'Ask about the last movie they watched', 5, 'medium', 'inner circle'),
  ('Music Genre', 'Ask what kind of music they like', 5, 'medium', 'outer circle'),
  ('Favorite Season', 'Ask what their favorite season is and why', 5, 'medium', 'strangers'),
  ('Dream Job', 'Ask what they would do if they could do anything', 10, 'hard', 'inner circle'),
  ('Book Recommendation', 'Ask for a book recommendation', 10, 'hard', 'outer circle'),
  ('Hidden Talent', 'Ask if they have any hidden talents', 10, 'hard', 'inner circle'),
  ('Best Advice', 'Ask for the best advice they ever received', 10, 'hard', 'strangers'),
  ('Life Highlight', 'Ask about a highlight from their past year', 10, 'hard', 'outer circle');

-- -----------------------
-- Seed users
-- -----------------------
INSERT INTO "user" (username, email, total_points)
VALUES
  ('alice', 'alice@example.com', 0),
  ('bob', 'bob@example.com', 0),
  ('carol', 'carol@example.com', 0),
  ('dave', 'dave@example.com', 0);

-- -----------------------
-- Seed user_challenges
-- -----------------------
-- Daily challenge (same for all users)
INSERT INTO user_challenge (user_id, challenge_id, overwritten_points, challenge_title, completed, type)
SELECT u.id, c.id, c.points, c.title, false, 'daily'
FROM "user" u, challenge c
WHERE c.title = 'Say Hello';

-- Personal challenge (random per user)
WITH user_list AS (
  SELECT id AS user_id, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM "user"
),
challenge_list AS (
  SELECT id, points, title, ROW_NUMBER() OVER (ORDER BY random()) AS rn
  FROM challenge
  WHERE title != 'Say Hello'
)
INSERT INTO user_challenge (user_id, challenge_id, overwritten_points, challenge_title, completed, type)
SELECT u.user_id, c.id, c.points, c.title, false, 'personal'
FROM user_list u
JOIN challenge_list c ON u.rn = c.rn
LIMIT (SELECT COUNT(*) FROM "user");

-- Random challenges (4 per user)
INSERT INTO user_challenge (user_id, challenge_id, overwritten_points, challenge_title, completed, type)
SELECT u.id, ch.id, ch.points, ch.title, false, 'random'
FROM "user" u
JOIN LATERAL (
    SELECT ch2.id, ch2.points, ch2.title
    FROM challenge ch2
    WHERE ch2.title <> 'Say Hello'
      AND NOT EXISTS (
        SELECT 1
        FROM user_challenge uc
        WHERE uc.user_id = u.id
          AND uc.type = 'personal'
          AND uc.challenge_title = ch2.title
      )
    ORDER BY random()
    LIMIT 4
) ch ON TRUE;
