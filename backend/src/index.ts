import 'dotenv/config';
import express, { Request, Response } from 'express';
const morgan = require('morgan');
const cors = require('cors');
import helmet from 'helmet';
import { ENV } from './config/env';
import http from 'http';
import { Server } from 'socket.io';
import { SocketService } from './services/socketService';
import path from 'path';

import authRoutes from './routes/authRoutes';
import challengesRoutes from './routes/challengesRoutes';
import leaderboardRoutes from './routes/leaderboardRoutes';
import historyRoutes from './routes/historyRoutes';
import locationRoutes from './routes/locationRoutes';
import uploadRoutes from './routes/uploadRoutes';

const app = express();

app.use(express.json());
app.use(morgan('dev'));
app.use(cors());
// Helmet setup: allow image loading from self
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
  })
);

// Serve static uploads
app.use('/uploads', express.static(path.join(__dirname, '../public/uploads')));

app.use('/api/auth', authRoutes);
app.use('/api/challenges', challengesRoutes);
app.use('/api/leaderboard', leaderboardRoutes);
app.use('/api/history', historyRoutes);
app.use('/api/location', locationRoutes);
app.use('/api/upload', uploadRoutes);

app.get('/', (_, res: Response) => {
  res.send('home url');
});

const httpServer = http.createServer(app);
const io = new Server(httpServer, {
  cors: {
    origin: '*', // Adjust in production
    methods: ['GET', 'POST'],
  },
});

// Initialize Socket Service
new SocketService(io);

httpServer.listen(ENV.PORT, () => {
  console.log(`App listening on http://localhost:${ENV.PORT}`);
});
