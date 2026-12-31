import crypto from 'node:crypto';
import { getDb } from '../sqlite.js';

function mapUser(row) {
  if (!row) return null;
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    passwordHash: row.password_hash,
    emailVerified: Boolean(row.email_verified),
    verificationCode: row.verification_code || null,
    verificationExpiresAt: row.verification_expires_at || null,
    isActive: Boolean(row.is_active),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

export const userRepository = {
  findById(id) {
    const row = getDb()
      .prepare('SELECT * FROM users WHERE id = ?')
      .get(id);
    return mapUser(row);
  },

  findByEmail(email) {
    const row = getDb()
      .prepare('SELECT * FROM users WHERE email = ? COLLATE NOCASE')
      .get(email.trim());
    return mapUser(row);
  },

  create({
    name,
    email,
    passwordHash,
    verificationCode = null,
    verificationExpiresAt = null,
  }) {
    const id = crypto.randomUUID();
    getDb()
      .prepare(
        `INSERT INTO users (
           id, name, email, password_hash, verification_code, verification_expires_at
         ) VALUES (?, ?, ?, ?, ?, ?)`,
      )
      .run(
        id,
        name.trim(),
        email.trim().toLowerCase(),
        passwordHash,
        verificationCode,
        verificationExpiresAt,
      );

    return this.findById(id);
  },

  markEmailVerified(id) {
    getDb()
      .prepare(
        `UPDATE users
         SET email_verified = 1,
             verification_code = NULL,
             verification_expires_at = NULL,
             updated_at = datetime('now')
         WHERE id = ?`,
      )
      .run(id);
    return this.findById(id);
  },

  updateVerificationCode(id, code, expiresAt) {
    getDb()
      .prepare(
        `UPDATE users
         SET verification_code = ?,
             verification_expires_at = ?,
             updated_at = datetime('now')
         WHERE id = ?`,
      )
      .run(code, expiresAt, id);
    return this.findById(id);
  },
};
