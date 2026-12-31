/**
 * Minimal SQL migration runner.
 *
 * Applies every database/migrations/*.sql file in filename order exactly once,
 * recording applied files in `schema_migrations`. Each file runs in a
 * transaction. Run with: npm run migrate
 *
 * Requires DATABASE_URL in backend_node/.env (or the environment).
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { pool } from './pool.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const migrationsDir = path.resolve(__dirname, '../../../database/migrations');

async function main() {
  if (!pool) {
    console.error(
      'DATABASE_URL is not set. Create backend_node/.env from .env.example and point it at PostgreSQL.',
    );
    process.exitCode = 1;
    return;
  }

  await pool.query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      filename   text PRIMARY KEY,
      applied_at timestamptz NOT NULL DEFAULT now()
    );
  `);

  const files = fs
    .readdirSync(migrationsDir)
    .filter((name) => name.endsWith('.sql'))
    .sort();

  if (files.length === 0) {
    console.log(`No .sql migrations found in ${migrationsDir}`);
    return;
  }

  for (const file of files) {
    const { rows } = await pool.query(
      'SELECT 1 FROM schema_migrations WHERE filename = $1',
      [file],
    );
    if (rows.length > 0) {
      console.log(`skip    ${file} (already applied)`);
      continue;
    }

    const sql = fs.readFileSync(path.join(migrationsDir, file), 'utf8');
    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      await client.query(sql);
      await client.query(
        'INSERT INTO schema_migrations (filename) VALUES ($1)',
        [file],
      );
      await client.query('COMMIT');
      console.log(`applied ${file}`);
    } catch (error) {
      await client.query('ROLLBACK');
      console.error(`FAILED  ${file}`);
      throw error;
    } finally {
      client.release();
    }
  }

  console.log('All migrations applied.');
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    if (pool) await pool.end();
  });
