-- migrations/002_add_challenge_title.sql
-- Add unique constraint to column email from user table

ALTER TABLE "user" ADD CONSTRAINT user_email_unique UNIQUE (email);
