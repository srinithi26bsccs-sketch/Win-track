import { closeDb, getDb } from './sqlite.js';
import { config } from '../config.js';

const db = getDb();
const tables = db
  .prepare(
    `SELECT name FROM sqlite_master
     WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
     ORDER BY name`,
  )
  .all()
  .map((row) => row.name);

const skillCount = db.prepare('SELECT COUNT(*) AS count FROM skills').get().count;

console.log(`SQLite initialized at: ${config.sqlitePath}`);
console.log(`Tables (${tables.length}): ${tables.join(', ')}`);
console.log(`Seeded built-in skills: ${skillCount}`);

closeDb();
