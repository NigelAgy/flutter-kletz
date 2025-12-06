import { Prisma } from "../generated/prisma/client";
import prisma from "../prisma";
import { ChallengeType } from "../constants/databaseConstants";

export async function assignInitialChallenges(
  user: Prisma.userGetPayload<{}>
): Promise<boolean> {
  // ASSIGN DAILY CHALLENGE
  const dailyChallenge = await prisma.daily_challenge_state.findFirst({});

  if (!dailyChallenge) return false;

  const dailyChallengeTitleObj = await prisma.challenge.findFirst({
    where: { id: dailyChallenge.challenge_id },
    select: { title: true },
  });
  if (!dailyChallengeTitleObj) return false;

  await prisma.userChallenge.create({
    data: {
      user_id: user.id,
      challenge_id: dailyChallenge.challenge_id,
      overwritten_points: dailyChallenge.overwritten_points,
      challenge_title: dailyChallengeTitleObj.title,
      completed: false,
      type: ChallengeType.Daily,
    },
  });

  // ASSIGN PERSONAL/WEEKLY
  const availableChallenges = await prisma.challenge.findMany({
    where: {
      id: { not: dailyChallenge.challenge_id },
    },
  });

  if (availableChallenges.length < 4) return false;

  const randomOrder = availableChallenges.sort(() => Math.random() - 0.5);
  const weeklyChallenges = randomOrder.slice(0, 4);

  for (const ch of weeklyChallenges) {
    await prisma.userChallenge.create({
      data: {
        user_id: user.id,
        challenge_id: ch.id,
        overwritten_points: ch.points,
        challenge_title: ch.title,
        completed: false,
        type: ChallengeType.Personal,
      },
    });
  }

  // ASSIGN ALL/EXTRA CHALLENGES
  const allChallenges = await prisma.challenge.findMany({
    select: { id: true, title: true, points: true },
  });

  await prisma.userChallenge.createMany({
    data: allChallenges.map((ch) => ({
      user_id: user.id,
      challenge_id: ch.id,
      overwritten_points: ch.points,
      challenge_title: ch.title,
      completed: false,
      type: ChallengeType.Extra,
    })),
  });

  return true;
}
