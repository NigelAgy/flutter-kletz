-- Update user_challenge overwritten_points to match the new challenge points
UPDATE user_challenge uc
SET overwritten_points = c.points
FROM challenge c
WHERE uc.challenge_id = c.id;

-- Update daily_challenge_state overwritten_points to match the new challenge points
UPDATE daily_challenge_state dcs
SET overwritten_points = c.points
FROM challenge c
WHERE dcs.challenge_id = c.id;

