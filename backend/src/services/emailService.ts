// Email service - currently logs verification codes instead of sending emails

export async function sendVerificationEmail(
  receiver: string,
  code: string
): Promise<boolean> {
  try {
    // Log verification code instead of sending email
    console.log("=".repeat(50));
    console.log(`📧 Verification code for ${receiver}:`);
    console.log(`   Code: ${code}`);
    console.log("=".repeat(50));

    return true;
  } catch (err) {
    console.error("Error while logging verification code", err);
    return false;
  }
}
