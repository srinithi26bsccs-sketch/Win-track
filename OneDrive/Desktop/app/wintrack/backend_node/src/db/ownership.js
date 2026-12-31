import { AppError } from '../middleware/errorHandler.js';
import { getDb } from './sqlite.js';

/**
 * Verifies that a record in [table] belongs to [ownerId] using a safe
 * parameterized query. Throws 404 NOT_FOUND otherwise (never leaks existence).
 */
export function assertRecordOwnership(table, id, ownerId, label = 'Record') {
  const allowedTables = new Set(['achievements', 'evidence', 'reports']);
  if (!allowedTables.has(table)) {
    throw new Error(`Unsupported ownership table: ${table}`);
  }

  const row = getDb()
    .prepare(`SELECT id FROM ${table} WHERE id = ? AND owner_id = ?`)
    .get(id, ownerId);

  if (!row) {
    throw new AppError(404, 'NOT_FOUND', `${label} not found.`);
  }
  return row.id;
}
