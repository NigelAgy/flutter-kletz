-- ⚠️ SEEDING DISABLED - This migration has been disabled to prevent accidental data loss
-- If you need to run this migration, uncomment the statements below and run manually

-- Remove all existing challenges (cascades to daily_challenge_state, user_challenge)
-- History will have challenge_id set to NULL due to SetNull constraint
-- DELETE FROM challenge;

-- Insert new Small Talk challenges
-- INSERT INTO challenge (title, description, points, difficulty, category)
-- VALUES
--   ('Say Hello', 'Greet someone in your inner circle', 2, 'easy', 'inner circle'),
--   ('Weather Chat', 'Comment on the weather to a stranger', 2, 'easy', 'strangers'),
--   ('Weekend Plans', 'Ask someone about their weekend plans', 2, 'easy', 'outer circle'),
--   ('Compliment Outfit', 'Compliment something someone is wearing', 2, 'easy', 'strangers'),
--   ('Coffee Preference', 'Ask if they prefer coffee or tea', 5, 'medium', 'inner circle'),
--   ('Local Recommendation', 'Ask for a cafe or restaurant recommendation', 5, 'medium', 'strangers'),
--   ('Travel Dreams', 'Ask about a place they want to visit', 5, 'medium', 'outer circle'),
--   ('Recent Movie', 'Ask about the last movie they watched', 5, 'medium', 'inner circle'),
--   ('Music Genre', 'Ask what kind of music they like', 5, 'medium', 'outer circle'),
--   ('Favorite Season', 'Ask what their favorite season is and why', 5, 'medium', 'strangers'),
--   ('Dream Job', 'Ask what they would do if they could do anything', 10, 'hard', 'inner circle'),
--   ('Book Recommendation', 'Ask for a book recommendation', 10, 'hard', 'outer circle'),
--   ('Hidden Talent', 'Ask if they have any hidden talents', 10, 'hard', 'inner circle'),
--   ('Best Advice', 'Ask for the best advice they ever received', 10, 'hard', 'strangers'),
--   ('Life Highlight', 'Ask about a highlight from their past year', 10, 'hard', 'outer circle');

-- Note: This migration does not re-assign challenges to existing users to avoid complex logic.
-- New challenges will appear when users refresh or get new assignments.
-- If you want to force new assignments, you would need to clear user_challenge table and re-run assignment logic.

