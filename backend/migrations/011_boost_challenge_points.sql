-- Boost challenge points significantly
-- 2 -> 50
-- 5 -> 150
-- 10 -> 300

UPDATE challenge SET points = 50 WHERE points = 2;
UPDATE challenge SET points = 150 WHERE points = 5;
UPDATE challenge SET points = 300 WHERE points = 10;

