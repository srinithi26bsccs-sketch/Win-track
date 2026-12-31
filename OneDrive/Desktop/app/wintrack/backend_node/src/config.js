import dotenv from 'dotenv';

dotenv.config();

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
  corsOrigins: parseCorsOrigins(process.env.CORS_ORIGIN),
};

export const hasDatabase = Boolean(config.databaseUrl);
