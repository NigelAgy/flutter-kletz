import { Prisma } from "../generated/prisma/client";
import prisma from "../prisma";
import { ChallengeType } from "../constants/databaseConstants";

/**
 * Assigns initial challenges (daily, weekly, extra) to a new user.
 *
 * @param {Prisma.userGetPayload<{}>} user - The user to assign challenges to.
 * @returns {Promise<boolean>} Returns true if challenges were assigned successfully.
 */
export async function assignInitialChallenges(
  user: Prisma.userGetPayload<{}>
): Promise<boolean> {
  try {
    // 1. Determine the current Daily Challenge
    let dailyChallengeId: string;
    let dailyChallengePoints: number;
    let dailyChallengeTitle: string;

    const dailyChallengeState = await prisma.daily_challenge_state.findFirst({});

    if (dailyChallengeState) {
      const dailyChallengeObj = await prisma.challenge.findUnique({
        where: { id: dailyChallengeState.challenge_id },
      });
      if (!dailyChallengeObj) {
        console.error(`Daily challenge with id ${dailyChallengeState.challenge_id} not found`);
        return false;
      }
      dailyChallengeId = dailyChallengeState.challenge_id;
      dailyChallengePoints = dailyChallengeState.overwritten_points;
      dailyChallengeTitle = dailyChallengeObj.title;
    } else {
      // Fallback: use first available challenge
      console.warn(`No daily challenge state found, using first available challenge as fallback`);
      const firstChallenge = await prisma.challenge.findFirst({
        orderBy: { id: 'asc' },
      });
      if (!firstChallenge) {
        console.error(`No challenges found in database`);
        return false;
      }
      dailyChallengeId = firstChallenge.id;
      dailyChallengePoints = firstChallenge.points;
      dailyChallengeTitle = firstChallenge.title;
    }

    // 2. Assign Daily Challenge if missing
    // We check if the user has ANY daily challenge. If not, assign the current one.
    // If they have one, we assume it's correct or we don't touch it to preserve history/state.
    const hasDaily = await prisma.userChallenge.findFirst({
      where: { user_id: user.id, type: ChallengeType.Daily },
    });

    if (!hasDaily) {
      await prisma.userChallenge.create({
        data: {
          user_id: user.id,
          challenge_id: dailyChallengeId,
          overwritten_points: dailyChallengePoints,
          challenge_title: dailyChallengeTitle,
          completed: false,
          type: ChallengeType.Daily,
        },
      });
    }

    // 3. Assign Personal Challenges if not enough
    const personalChallenges = await prisma.userChallenge.findMany({
      where: { user_id: user.id, type: ChallengeType.Personal },
      select: { challenge_id: true },
    });

    if (personalChallenges.length < 4) {
      const needed = 4 - personalChallenges.length;
      
      // Exclude existing personal challenges and the daily challenge
      // (to ensure variety, though Daily is a different type)
      const excludeIds = personalChallenges.map((uc) => uc.challenge_id);
      if (!excludeIds.includes(dailyChallengeId)) {
        excludeIds.push(dailyChallengeId);
      }

      const availableChallenges = await prisma.challenge.findMany({
        where: {
          id: { notIn: excludeIds },
        },
      });

      if (availableChallenges.length >= needed) {
        const randomOrder = availableChallenges.sort(() => Math.random() - 0.5);
        const toAdd = randomOrder.slice(0, needed);

        for (const ch of toAdd) {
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
      } else {
        console.warn(`Not enough available challenges to fill personal challenges (needed ${needed}, available ${availableChallenges.length})`);
      }
    }

    // 4. Assign Extra Challenges
    // We assign ALL challenges as extra, skipping duplicates (based on unique constraint user_id+challenge_id+type)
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
      skipDuplicates: true,
    });

    console.log(`Successfully assigned/verified initial challenges for user ${user.id}`);
    return true;
  } catch (error) {
    console.error(`Error in assignInitialChallenges for user ${user.id}:`, error);
    return false;
  }
}
