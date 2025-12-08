// APP AGE MINIMUM
export const MINIMUM_AGE = 16;

// VERIFICATION CONSTANTS
export const VERIFICATION_SUBJECT = "Verification code";
export const VERIFICATION_BODY = "Your verification code is";
export const VERIFICATION_CODE_EXPIRES_AT = () =>
  new Date(Date.now() + 5 * 60 * 1000);

export const DEFAULT_LEADERBOARD_LIMIT = 10;
