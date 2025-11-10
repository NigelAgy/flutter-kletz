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

const app = express();

app.use(express.json());
app.use(morgan("dev"));
app.use(cors());
app.use(helmet());

app.use("/api/auth", authRoutes);
app.use("/api/challenges", challengesRoutes);

app.get("/", (_, res: Response) => {
  res.send("home url");
});

const options = {
  key: fs.readFileSync(path.join(__dirname, "/../cert/localhost-key.pem")),
  cert: fs.readFileSync(path.join(__dirname, "/../cert/localhost.pem")),
};

const server = https.createServer(options, app);
server.listen(ENV.PORT, () => {
  console.log(`App listening on https://localhost:${ENV.PORT}`);
});
