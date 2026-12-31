import { getDb } from '../db/sqlite.js';

const startedAt = new Date().toISOString();

export const healthController = {
  getHealth(_req, res) {
    res.json({
      status: 'ok',
      service: 'wintrack-api',
      version: '0.1.0',
      startedAt,
      time: new Date().toISOString(),
      database: 'sqlite',
    });
  },

  getDbHealth(_req, res, next) {
    try {
      const result = getDb().prepare('SELECT 1 AS ok').get();
      return res.json({ status: 'ok', database: 'sqlite', result });
    } catch (error) {
      return next(error);
    }
  },
};
