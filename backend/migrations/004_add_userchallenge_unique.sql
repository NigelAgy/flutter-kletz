ALTER TABLE user_challenge
ADD CONSTRAINT uc_user_challenge_unique UNIQUE (user_id, challenge_id, type);
