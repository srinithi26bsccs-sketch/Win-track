import pg from 'pg';

import { config, hasDatabase } from '../config.js';

const { Pool } = pg;

/**
 * Shared PostgreSQL connection pool.
 *
 * The pool is created lazily and does NOT connect at import time, so the API
 * can still boot and serve /api/health before PostgreSQL is installed.
 * Any route that actually queries the database should use `query()` and will
 * receive a clear error when DATABASE_URL is missing.
 */
export const pool = hasDatabase
  ? new Pool({
      connectionString: config.databaseUrl,
      connectionTimeoutMillis: 4000,
      idleTimeoutMillis: 30_000,
    })
  : null;

export class DatabaseNotConfiguredError extends Error {
  constructor() {
    super(
      'DATABASE_URL is not configured. Copy backend_node/.env.example to .env and set a PostgreSQL connection string.',
    );
    this.code = 'DB_NOT_CONFIGURED';
  }
}

export async function query(text, params) {
  if (!pool) throw new DatabaseNotConfiguredError();
  return pool.query(text, params);
}
