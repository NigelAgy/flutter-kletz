import "dotenv/config";
import express, { Request, Response } from "express";
const morgan = require("morgan");
const cors = require("cors");
import helmet from "helmet";
import { ENV } from "./config/env";
import https from "https";
import fs from "fs";
import path from "path";

import authRoutes from "./routes/authRoutes";
import challengesRoutes from "./routes/challengesRoutes";
import leaderboardRoutes from "./routes/leaderboardRoutes";
import historyRoutes from "./routes/historyRoutes";
import locationRoutes from "./routes/locationRoutes";

const app = express();

app.use(express.json());
app.use(morgan("dev"));
app.use(cors());
app.use(helmet());

app.use("/api/auth", authRoutes);
app.use("/api/challenges", challengesRoutes);
app.use("/api/leaderboard", leaderboardRoutes);
app.use("/api/history", historyRoutes);
app.use("/api/location", locationRoutes);

app.get("/", (_, res: Response) => {
  res.send("home url");
});

app.listen(ENV.PORT, "0.0.0.0", () => {
  console.log(`App listening on http://0.0.0.0:${ENV.PORT}`);
});
