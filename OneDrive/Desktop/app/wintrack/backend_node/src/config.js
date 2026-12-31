import dotenv from 'dotenv';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

dotenv.config();

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const backendRoot = path.resolve(__dirname, '..');

function parseCorsOrigins(value) {
  if (!value || value.trim() === '*') return '*';
  return value
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}

export const config = {
  port: Number(process.env.PORT) || 4000,
  nodeEnv: process.env.NODE_ENV || 'development',
  databaseUrl: process.env.DATABASE_URL || '',
  sqlitePath:
    process.env.SQLITE_PATH || path.join(backendRoot, 'data', 'wintrack.db'),
  jwtSecret:
    process.env.JWT_SECRET || 'wintrack-dev-secret-change-in-production',
  jwtExpiresInSeconds: Number(process.env.JWT_EXPIRES_IN_SECONDS) || 60 * 60 * 24 * 7,
  corsOrigins: parseCorsOrigins(process.env.CORS_ORIGIN),
};

export const hasDatabase = Boolean(config.databaseUrl);
