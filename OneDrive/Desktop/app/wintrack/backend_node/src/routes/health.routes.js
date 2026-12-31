import { Router } from 'express';

import { pool } from '../db/pool.js';

const router = Router();

const startedAt = new Date().toISOString();

/** Liveness + configuration report. Does NOT touch the database. */
router.get('/', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'wintrack-api',
    version: '0.1.0',
    startedAt,
    time: new Date().toISOString(),
    database: pool ? 'configured' : 'not_configured',
  });
});

/** Readiness probe that actually runs SELECT 1. */
router.get('/db', async (_req, res, next) => {
  try {
    if (!pool) {
      return res.status(503).json({
        status: 'error',
        database: 'not_configured',
        message: 'Set DATABASE_URL and run npm run migrate.',
      });
    }
    const result = await pool.query('SELECT 1 AS ok');
    return res.json({ status: 'ok', database: 'up', result: result.rows[0] });
  } catch (error) {
    return next(error);
  }
});

export default router;
