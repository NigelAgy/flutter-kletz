import express, { Request, Response } from "express";
import authRoutes from "./routes/authRoutes";

const dotenv = require("dotenv").config();
const https = require("https");
const fs = require("fs");
const path = require("path");
const morgan = require("morgan");
const port = process.env.PORT || 4500;

const app = express();

app.use("/api/auth", authRoutes);
app.use(morgan("dev"));

app.get("/", (req: Request, res: Response) => {
  res.send("home url");
});

const options = {
  key: fs.readFileSync(path.join(__dirname, "/../cert/localhost-key.pem")),
  cert: fs.readFileSync(path.join(__dirname, "/../cert/localhost.pem")),
};

const server = https.createServer(options, app);

server.listen(port, () => {
  console.log(`App listening on https://localhost:${port}`);
});
