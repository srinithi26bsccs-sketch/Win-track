import cors from 'cors';
import express from 'express';

import { config } from './config.js';
import { errorHandler, notFound } from './middleware/errorHandler.js';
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

  // Feature routers are added by later guide commits:
  //   /api/auth         (Commits 06–07)
  //   /api/profiles     (Commit 08)
  //   /api/achievements (Commits 09–12, 16–17)
  //   /api/evidence     (Commits 13–14, 23)
  //   /api/skills       (Commit 15)
  //   /api/reports      (Commits 18–21)
  //   /api/settings     (Commit 26)

  app.use(notFound);
  app.use(errorHandler);

  return app;
}
