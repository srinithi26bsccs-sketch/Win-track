import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';

import { config } from '../config.js';

let dbInstance = null;

const SCHEMA_SQL = `
  PRAGMA foreign_keys = ON;

  CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE COLLATE NOCASE,
    password_hash TEXT NOT NULL,
    email_verified INTEGER NOT NULL DEFAULT 0,
    verification_code TEXT,
    verification_expires_at TEXT,
    is_active INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE TABLE IF NOT EXISTS achievements (
    id TEXT PRIMARY KEY,
    owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    achieved_on TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT 'other',
    organization TEXT NOT NULL DEFAULT '',
    outcomes TEXT NOT NULL DEFAULT '',
    is_archived INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_achievements_owner_date
    ON achievements (owner_id, achieved_on DESC);

  CREATE TABLE IF NOT EXISTS sessions (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    refresh_token_hash TEXT NOT NULL UNIQUE,
    user_agent TEXT NOT NULL DEFAULT '',
    expires_at TEXT NOT NULL,
    revoked_at TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_sessions_user
    ON sessions (user_id, revoked_at);

  CREATE TABLE IF NOT EXISTS profiles (
    user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    role_type TEXT NOT NULL DEFAULT 'student'
      CHECK (role_type IN ('student', 'professional')),
    headline TEXT NOT NULL DEFAULT '',
    organization TEXT NOT NULL DEFAULT '',
    department_or_role TEXT NOT NULL DEFAULT '',
    location TEXT NOT NULL DEFAULT '',
    bio TEXT NOT NULL DEFAULT '',
    graduation_or_experience TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );
`;

function ensureUserVerificationColumns(db) {
  const columns = db.prepare('PRAGMA table_info(users)').all();
  const names = new Set(columns.map((c) => c.name));
  if (!names.has('email_verified')) {
    db.exec(
      'ALTER TABLE users ADD COLUMN email_verified INTEGER NOT NULL DEFAULT 0',
    );
  }
  if (!names.has('verification_code')) {
    db.exec('ALTER TABLE users ADD COLUMN verification_code TEXT');
  }
  if (!names.has('verification_expires_at')) {
    db.exec('ALTER TABLE users ADD COLUMN verification_expires_at TEXT');
  }
}

/**
 * Returns the singleton SQLite DatabaseSync instance, initializing the
 * database directory and schema on first access.
 */
export function getDb(customPath) {
  if (dbInstance) return dbInstance;

  const targetPath = customPath || config.sqlitePath;
  if (targetPath !== ':memory:') {
    fs.mkdirSync(path.dirname(targetPath), { recursive: true });
  }

  const db = new DatabaseSync(targetPath);
  if (targetPath !== ':memory:') {
    db.exec('PRAGMA journal_mode = WAL;');
  }
  db.exec(SCHEMA_SQL);
  ensureUserVerificationColumns(db);
  dbInstance = db;
  return dbInstance;
}

/** Closes and resets the singleton connection (primarily for tests). */
export function closeDb() {
  if (dbInstance) {
    dbInstance.close();
    dbInstance = null;
  }
}
