import { Request, Response } from "express";

export function registerUser(req: Request, res: Response) {
  return res.send("register user endpoint");
}

export function loginUser(req: Request, res: Response) {
  return res.send("login user endpoint");
}

export function refreshToken(req: Request, res: Response) {
  return res.send("refresh token endpoint");
}

export function logoutUser(req: Request, res: Response) {
  return res.send("logout user endpoint");
}

export function getCurrentUser(req: Request, res: Response) {
  return res.send("get current user endpoint");
}
