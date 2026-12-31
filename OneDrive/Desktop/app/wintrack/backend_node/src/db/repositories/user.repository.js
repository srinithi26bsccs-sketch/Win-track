import crypto from 'node:crypto';
import { getDb } from '../sqlite.js';

function mapUser(row) {
  if (!row) return null;
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    passwordHash: row.password_hash,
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

  create({ name, email, passwordHash }) {
    const id = crypto.randomUUID();
    getDb()
      .prepare(
        `INSERT INTO users (id, name, email, password_hash)
         VALUES (?, ?, ?, ?)`,
      )
      .run(id, name.trim(), email.trim().toLowerCase(), passwordHash);

    return this.findById(id);
  },
};
