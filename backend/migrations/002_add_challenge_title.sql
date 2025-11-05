-- migrations/002_add_challenge_title.sql
-- Add challenge_title column to user_challenge

ALTER TABLE user_challenge
ADD COLUMN challenge_title varchar(255) NOT NULL DEFAULT '';

-- Optional: create an index for faster lookups by title
CREATE INDEX IF NOT EXISTS idx_user_challenge_title ON user_challenge(challenge_title);

