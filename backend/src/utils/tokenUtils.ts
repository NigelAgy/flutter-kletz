import jwt, { type Secret } from "jsonwebtoken";
import { ENV } from "../config/env";

export function generateAccessToken(userId: string) {
  return jwt.sign({ userId }, ENV.JWT_ACCESS_SECRET as Secret, {
    expiresIn: "15m",
  });
}

export function generateRefreshToken(userId: string) {
  return jwt.sign({ userId }, ENV.JWT_REFRESH_SECRET as Secret, {
    expiresIn: "30d",
  });
}

export function verifyAccessToken(token: string) {
  return jwt.verify(token, ENV.JWT_ACCESS_SECRET as Secret) as {
    userId: string;
    iat?: number;
    exp?: number;
  };
}

export function verifyRefreshToken(token: string) {
  return jwt.verify(token, ENV.JWT_REFRESH_SECRET as Secret) as {
    userId: string;
    iat?: number;
    exp?: number;
  };
}
