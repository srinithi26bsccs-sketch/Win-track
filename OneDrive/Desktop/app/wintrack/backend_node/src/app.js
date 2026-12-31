import cors from 'cors';
import express from 'express';

import { config } from './config.js';
import { errorHandler, notFound } from './middleware/errorHandler.js';
import achievementsRouter from './routes/achievements.routes.js';
import authRouter from './routes/auth.routes.js';
import healthRouter from './routes/health.routes.js';

/** Builds the Express application without listening (easy to test). */
export function createApp() {
  const app = express();

  app.use(
    cors({
      origin: config.corsOrigins === '*' ? true : config.corsOrigins,
      credentials: true,
    }),
  );
  app.use(express.json({ limit: '2mb' }));

  app.get('/', (_req, res) => {
    res.json({
      name: 'WinTrack API',
      version: '0.1.0',
      health: '/api/health',
      databaseHealth: '/api/health/db',
    });
  });

  app.use('/api/health', healthRouter);
  app.use('/api/auth', authRouter);
  app.use('/api/achievements', achievementsRouter);

  app.use(notFound);
  app.use(errorHandler);

  return app;
}
