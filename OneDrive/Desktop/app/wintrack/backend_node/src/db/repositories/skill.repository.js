import crypto from 'node:crypto';
import { AppError } from '../../middleware/errorHandler.js';
import { getDb } from '../sqlite.js';

function mapSkill(row) {
  if (!row) return null;
  return {
    id: row.id,
    ownerId: row.owner_id || null,
    name: row.name,
    isBuiltIn: Boolean(row.is_built_in),
    createdAt: row.created_at,
  };
}

export const skillRepository = {
  listForOwner(ownerId) {
    const rows = getDb()
      .prepare(
        `SELECT * FROM skills
         WHERE owner_id IS NULL OR owner_id = ?
         ORDER BY is_built_in DESC, LOWER(name) ASC`,
      )
      .all(ownerId);
    return rows.map(mapSkill);
  },

  findDuplicate(ownerId, name) {
    const row = getDb()
      .prepare(
        `SELECT * FROM skills
         WHERE (owner_id IS NULL OR owner_id = ?)
           AND LOWER(name) = LOWER(?)`,
      )
      .get(ownerId, name.trim());
    return mapSkill(row);
  },

  createCustom(ownerId, name) {
    const trimmed = name.trim();
    const existing = this.findDuplicate(ownerId, trimmed);
    if (existing) {
      throw new AppError(
        409,
        'SKILL_EXISTS',
        `Skill "${existing.name}" already exists.`,
      );
    }

    const id = crypto.randomUUID();
    getDb()
      .prepare(
        `INSERT INTO skills (id, owner_id, name, is_built_in)
         VALUES (?, ?, ?, 0)`,
      )
      .run(id, ownerId, trimmed);

    const row = getDb().prepare('SELECT * FROM skills WHERE id = ?').get(id);
    return mapSkill(row);
  },

  deleteCustom(id, ownerId) {
    const result = getDb()
      .prepare(
        `DELETE FROM skills
         WHERE id = ? AND owner_id = ? AND is_built_in = 0`,
      )
      .run(id, ownerId);
    return result.changes > 0;
  },
};
