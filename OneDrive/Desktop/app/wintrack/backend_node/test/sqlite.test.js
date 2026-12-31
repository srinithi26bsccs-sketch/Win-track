import assert from 'node:assert/strict';
import { afterEach, beforeEach, test } from 'node:test';

import { assertRecordOwnership } from '../src/db/ownership.js';
import { achievementRepository } from '../src/db/repositories/achievement.repository.js';
import { userRepository } from '../src/db/repositories/user.repository.js';
import { closeDb, getDb } from '../src/db/sqlite.js';

let db;

beforeEach(() => {
  closeDb();
  db = getDb(':memory:');
});

afterEach(() => {
  closeDb();
});

test('SQLite schema creates all WinTrack tables and seeds 12 built-in skills', () => {
  const tables = db
    .prepare(
      `SELECT name FROM sqlite_master
       WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
       ORDER BY name`,
    )
    .all()
    .map((r) => r.name);

  assert.deepEqual(tables, [
    'achievement_skills',
    'achievements',
    'evidence',
    'profiles',
    'report_achievements',
    'reports',
    'sessions',
    'skills',
    'user_settings',
    'users',
  ]);

  const skillCount = db.prepare('SELECT COUNT(*) AS c FROM skills').get().c;
  assert.equal(skillCount, 12);
});

test('SQLite enforces foreign keys, CHECK constraints, and ownership checks', () => {
  const userA = userRepository.create({
    name: 'Alice',
    email: 'alice@example.com',
    passwordHash: 'salt:hash',
  });
  const userB = userRepository.create({
    name: 'Bob',
    email: 'bob@example.com',
    passwordHash: 'salt:hash',
  });

  const achA = achievementRepository.create(userA.id, {
    title: 'Built SQLite layer',
    achievedOn: '2026-12-31',
    category: 'technical',
  });

  // Ownership check passes for owner and throws 404 for non-owner
  assert.equal(
    assertRecordOwnership('achievements', achA.id, userA.id, 'Achievement'),
    achA.id,
  );
  assert.throws(
    () => assertRecordOwnership('achievements', achA.id, userB.id, 'Achievement'),
    { status: 404, code: 'NOT_FOUND' },
  );

  // CHECK constraint rejects invalid category
  assert.throws(() => {
    db.prepare(
      `INSERT INTO achievements (id, owner_id, title, achieved_on, category)
       VALUES ('bad-id', ?, 'Invalid', '2026-12-31', 'invalid_cat')`,
    ).run(userA.id);
  });

  // Deleting user cascades to their achievements
  db.prepare('DELETE FROM users WHERE id = ?').run(userA.id);
  const remaining = db
    .prepare('SELECT COUNT(*) AS c FROM achievements WHERE owner_id = ?')
    .get(userA.id).c;
  assert.equal(remaining, 0);
});
