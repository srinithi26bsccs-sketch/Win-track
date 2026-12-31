import crypto from 'node:crypto';
import { getDb } from '../sqlite.js';

function mapAchievement(row) {
  if (!row) return null;
  return {
    id: row.id,
    ownerId: row.owner_id,
    title: row.title,
    description: row.description,
    achievedOn: row.achieved_on,
    category: row.category,
    organization: row.organization,
    outcomes: row.outcomes,
    isArchived: Boolean(row.is_archived),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

export const achievementRepository = {
  listByOwner(ownerId, { includeArchived = false } = {}) {
    const sql = includeArchived
      ? 'SELECT * FROM achievements WHERE owner_id = ? ORDER BY achieved_on DESC, created_at DESC'
      : 'SELECT * FROM achievements WHERE owner_id = ? AND is_archived = 0 ORDER BY achieved_on DESC, created_at DESC';

    const rows = getDb().prepare(sql).all(ownerId);
    return rows.map(mapAchievement);
  },

  findByIdForOwner(id, ownerId) {
    const row = getDb()
      .prepare('SELECT * FROM achievements WHERE id = ? AND owner_id = ?')
      .get(id, ownerId);
    return mapAchievement(row);
  },

  create(ownerId, data) {
    const id = crypto.randomUUID();
    getDb()
      .prepare(
        `INSERT INTO achievements (
           id, owner_id, title, description, achieved_on, category, organization, outcomes
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      )
      .run(
        id,
        ownerId,
        data.title.trim(),
        (data.description || '').trim(),
        data.achievedOn,
        data.category || 'other',
        (data.organization || '').trim(),
        (data.outcomes || '').trim(),
      );

    return this.findByIdForOwner(id, ownerId);
  },

  updateForOwner(id, ownerId, patch) {
    const existing = this.findByIdForOwner(id, ownerId);
    if (!existing) return null;

    const next = {
      title: patch.title !== undefined ? patch.title.trim() : existing.title,
      description:
        patch.description !== undefined
          ? patch.description.trim()
          : existing.description,
      achievedOn:
        patch.achievedOn !== undefined ? patch.achievedOn : existing.achievedOn,
      category:
        patch.category !== undefined ? patch.category : existing.category,
      organization:
        patch.organization !== undefined
          ? patch.organization.trim()
          : existing.organization,
      outcomes:
        patch.outcomes !== undefined ? patch.outcomes.trim() : existing.outcomes,
      isArchived:
        patch.isArchived !== undefined
          ? Number(Boolean(patch.isArchived))
          : Number(existing.isArchived),
    };

    getDb()
      .prepare(
        `UPDATE achievements
         SET title = ?, description = ?, achieved_on = ?, category = ?,
             organization = ?, outcomes = ?, is_archived = ?,
             updated_at = datetime('now')
         WHERE id = ? AND owner_id = ?`,
      )
      .run(
        next.title,
        next.description,
        next.achievedOn,
        next.category,
        next.organization,
        next.outcomes,
        next.isArchived,
        id,
        ownerId,
      );

    return this.findByIdForOwner(id, ownerId);
  },

  deleteForOwner(id, ownerId) {
    const result = getDb()
      .prepare('DELETE FROM achievements WHERE id = ? AND owner_id = ?')
      .run(id, ownerId);
    return result.changes > 0;
  },
};
