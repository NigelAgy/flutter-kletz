import "dotenv/config";
import { PrismaClient } from "../src/generated/prisma/client";

/**
 * Script to reset all challenges to not done status
 * Uses PROD_DATABASE_URL environment variable
 */
async function resetAllChallenges() {
  const prodDatabaseUrl = process.env.PROD_DATABASE_URL;

  if (!prodDatabaseUrl) {
    console.error("❌ Error: PROD_DATABASE_URL environment variable is not set");
    console.error("Please set PROD_DATABASE_URL in your .env file or environment");
    process.exit(1);
  }

  // Create Prisma client with production database URL
  const prisma = new PrismaClient({
    datasources: {
      db: {
        url: prodDatabaseUrl,
      },
    },
  });

  try {
    console.log("🔄 Connecting to production database...");
    console.log("⚠️  WARNING: This will set ALL challenges to not done!");
    console.log("");

    // Count current completed challenges
    const completedCount = await prisma.userChallenge.count({
      where: { completed: true },
    });

    const totalCount = await prisma.userChallenge.count();

    console.log(`📊 Current status:`);
    console.log(`   Total challenges: ${totalCount}`);
    console.log(`   Completed challenges: ${completedCount}`);
    console.log(`   Not completed challenges: ${totalCount - completedCount}`);
    console.log("");

    // Update all challenges to not done
    const result = await prisma.userChallenge.updateMany({
      where: {
        completed: true,
      },
      data: {
        completed: false,
      },
    });

    console.log(`✅ Successfully reset ${result.count} challenge(s) to not done`);
    console.log("");

    // Verify the update
    const remainingCompleted = await prisma.userChallenge.count({
      where: { completed: true },
    });

    if (remainingCompleted === 0) {
      console.log("✅ Verification: All challenges are now set to not done");
    } else {
      console.log(`⚠️  Warning: ${remainingCompleted} challenge(s) still marked as completed`);
    }
  } catch (error) {
    console.error("❌ Error resetting challenges:", error);
    process.exit(1);
  } finally {
    await prisma.$disconnect();
  }
}

// Run the script
resetAllChallenges();

