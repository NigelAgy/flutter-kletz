/*
  This logic is stupid and I know why but just run it like is.
  You could just drop the column directly but because I messed up locally
  it is not the way I had to do it. Just run it like is.
*/
ALTER TABLE "user" RENAME COLUMN age TO birthdate;
ALTER TABLE "user" DROP COLUMN birthdate;
ALTER TABLE "user" ADD COLUMN birthdate DATE;