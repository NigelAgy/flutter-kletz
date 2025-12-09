INSERT INTO daily_challenge_state (challenge_id, overwritten_points) 
SELECT id, points
FROM challenge
WHERE difficulty <> 'hard'
ORDER BY id
LIMIT 1;