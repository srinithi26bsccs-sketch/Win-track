import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';

import { config } from '../config.js';

let dbInstance = null;

const BUILT_IN_SKILLS = [
  ['skill-programming', 'Programming'],
  ['skill-system-design', 'System Design'],
  ['skill-communication', 'Communication'],
  ['skill-leadership', 'Leadership'],
  ['skill-teamwork', 'Teamwork'],
  ['skill-research', 'Research'],
  ['skill-problem-solving', 'Problem Solving'],
  ['skill-project-mgmt', 'Project Management'],
  ['skill-data-analysis', 'Data Analysis'],
  ['skill-public-speaking', 'Public Speaking'],
  ['skill-mentoring', 'Mentoring'],
  ['skill-writing', 'Technical Writing'],
];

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

  CREATE TABLE IF NOT EXISTS achievements (
    id TEXT PRIMARY KEY,
    owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    achieved_on TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT 'other'
      CHECK (category IN (
        'academic', 'technical', 'leadership', 'project',
        'award', 'certification', 'community', 'work', 'other'
      )),
    organization TEXT NOT NULL DEFAULT '',
    skills_json TEXT NOT NULL DEFAULT '[]',
    outcomes TEXT NOT NULL DEFAULT '',
    evidence_refs_json TEXT NOT NULL DEFAULT '[]',
    is_archived INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_achievements_owner_date
    ON achievements (owner_id, achieved_on DESC);

  CREATE TABLE IF NOT EXISTS skills (
    id TEXT PRIMARY KEY,
    owner_id TEXT REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    is_built_in INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE UNIQUE INDEX IF NOT EXISTS idx_skills_unique_per_owner
    ON skills (COALESCE(owner_id, ''), LOWER(name));

  CREATE TABLE IF NOT EXISTS achievement_skills (
    achievement_id TEXT NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
    skill_id TEXT NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    PRIMARY KEY (achievement_id, skill_id)
  );

  CREATE TABLE IF NOT EXISTS evidence (
    id TEXT PRIMARY KEY,
    owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    achievement_id TEXT NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
    file_name TEXT NOT NULL,
    mime_type TEXT NOT NULL,
    file_size INTEGER NOT NULL DEFAULT 0 CHECK (file_size >= 0),
    storage_key TEXT NOT NULL,
    review_status TEXT NOT NULL DEFAULT 'not_reviewed'
      CHECK (review_status IN ('not_reviewed', 'reviewed', 'needs_attention')),
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_evidence_owner_achievement
    ON evidence (owner_id, achievement_id);

  CREATE TABLE IF NOT EXISTS reports (
    id TEXT PRIMARY KEY,
    owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    report_type TEXT NOT NULL CHECK (report_type IN ('appraisal', 'resume')),
    period_label TEXT NOT NULL,
    content_json TEXT NOT NULL DEFAULT '{}',
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_reports_owner_created
    ON reports (owner_id, created_at DESC);

  CREATE TABLE IF NOT EXISTS report_achievements (
    report_id TEXT NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
    achievement_id TEXT NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
    PRIMARY KEY (report_id, achievement_id)
  );

  CREATE TABLE IF NOT EXISTS user_settings (
    user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    settings_json TEXT NOT NULL DEFAULT '{}',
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

function ensureAchievementColumns(db) {
  const columns = db.prepare('PRAGMA table_info(achievements)').all();
  const names = new Set(columns.map((c) => c.name));
  if (!names.has('skills_json')) {
    db.exec(
      "ALTER TABLE achievements ADD COLUMN skills_json TEXT NOT NULL DEFAULT '[]'",
    );
  }
  if (!names.has('evidence_refs_json')) {
    db.exec(
      "ALTER TABLE achievements ADD COLUMN evidence_refs_json TEXT NOT NULL DEFAULT '[]'",
    );
  }
}

function seedBuiltInSkills(db) {
  const stmt = db.prepare(
    `INSERT OR IGNORE INTO skills (id, owner_id, name, is_built_in)
     VALUES (?, NULL, ?, 1)`,
  );
  for (const [id, name] of BUILT_IN_SKILLS) {
    stmt.run(id, name);
  }
}

/**
 * Initializes schema, foreign keys, and built-in seed data on [db].
 */
export function initializeSchema(db) {
  db.exec(SCHEMA_SQL);
  ensureUserVerificationColumns(db);
  ensureAchievementColumns(db);
  seedBuiltInSkills(db);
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
  initializeSchema(db);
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
