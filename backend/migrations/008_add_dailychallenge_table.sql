CREATE TABLE IF NOT EXISTS daily_challenge_state (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_id uuid NOT NULL, 
  overwritten_points integer NOT NULL DEFAULT 0
);

ALTER TABLE daily_challenge_state
  ADD CONSTRAINT fk_dcs_challenge FOREIGN KEY (challenge_id) REFERENCES challenge(id) ON DELETE CASCADE;