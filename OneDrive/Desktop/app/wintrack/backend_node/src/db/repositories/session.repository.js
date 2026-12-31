import crypto from 'node:crypto';
import { getDb } from '../sqlite.js';

function hashToken(rawToken) {
  return crypto.createHash('sha256').update(rawToken).digest('hex');
}

function mapSession(row) {
  if (!row) return null;
  return {
    id: row.id,
    userId: row.user_id,
    expiresAt: row.expires_at,
    revokedAt: row.revoked_at || null,
    createdAt: row.created_at,
  };
}

export const sessionRepository = {
  create({ userId, userAgent = '', ttlSeconds = 60 * 60 * 24 * 7 }) {
    const id = crypto.randomUUID();
    const rawRefreshToken = crypto.randomBytes(32).toString('base64url');
    const tokenHash = hashToken(rawRefreshToken);
    const expiresAt = new Date(Date.now() + ttlSeconds * 1000).toISOString();

    getDb()
      .prepare(
        `INSERT INTO sessions (id, user_id, refresh_token_hash, user_agent, expires_at)
         VALUES (?, ?, ?, ?, ?)`,
      )
      .run(id, userId, tokenHash, String(userAgent).slice(0, 200), expiresAt);

    return {
      session: { id, userId, expiresAt },
      refreshToken: rawRefreshToken,
    };
  },

  findValidByRefreshToken(rawRefreshToken) {
    const tokenHash = hashToken(rawRefreshToken);
    const row = getDb()
      .prepare(
        `SELECT * FROM sessions
         WHERE refresh_token_hash = ? AND revoked_at IS NULL`,
      )
      .get(tokenHash);
    const session = mapSession(row);
    if (!session) return null;
    if (Date.parse(session.expiresAt) < Date.now()) {
      this.revokeById(session.id);
      return null;
    }
    return session;
  },

  revokeById(id) {
    getDb()
      .prepare(
        `UPDATE sessions SET revoked_at = datetime('now') WHERE id = ?`,
      )
      .run(id);
  },

  revokeByRefreshToken(rawRefreshToken) {
    const tokenHash = hashToken(rawRefreshToken);
    getDb()
      .prepare(
        `UPDATE sessions SET revoked_at = datetime('now') WHERE refresh_token_hash = ?`,
      )
      .run(tokenHash);
  },
};
