-- -----------------------
-- Seed challenges (15)
-- -----------------------
INSERT INTO challenge (title, description, points, difficulty, category)
VALUES
  ('Say Hello', 'Greet someone in your inner circle', 2, 'easy', 'inner circle'),
  ('Morning Greeting', 'Say good morning to a friend', 2, 'easy', 'inner circle'),
  ('Check-In', 'Ask someone how they are doing', 2, 'easy', 'outer circle'),
  ('Give Compliment', 'Compliment someone', 2, 'easy', 'strangers'),
  ('Share a Joke', 'Tell a joke to someone', 5, 'medium', 'inner circle'),
  ('Ask About Hobby', 'Ask someone about their hobby', 5, 'medium', 'outer circle'),
  ('Teach Something', 'Teach someone a small skill', 5, 'medium', 'strangers'),
  ('Dance Challenge', 'Dance with a stranger for 1 minute', 10, 'hard', 'strangers'),
  ('Sing Together', 'Sing a song with someone', 10, 'hard', 'outer circle'),
  ('Story Time', 'Tell a story to someone', 10, 'hard', 'inner circle'),
  ('New Greeting', 'Try a new greeting with someone', 2, 'easy', 'outer circle'),
  ('Random Question', 'Ask a random question', 5, 'medium', 'strangers'),
  ('High-Five', 'Give a high-five to someone', 2, 'easy', 'strangers'),
  ('Share Memory', 'Share a memory with someone', 5, 'medium', 'inner circle'),
  ('Mini Game', 'Play a 1-min game with someone', 10, 'hard', 'outer circle');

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

