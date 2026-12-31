import crypto from 'node:crypto';

const KEY_LENGTH = 64;

/** Hashes a plaintext password with a random 16-byte salt using scrypt. */
export function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, KEY_LENGTH).toString('hex');
  return `${salt}:${derived}`;
}

/** Verifies a plaintext password against a stored `salt:hash` string. */
export function verifyPassword(password, storedHash) {
  const [salt, keyHex] = String(storedHash).split(':');
  if (!salt || !keyHex) return false;

  const expected = Buffer.from(keyHex, 'hex');
  const actual = crypto.scryptSync(password, salt, expected.length);
  if (expected.length !== actual.length) return false;

  return crypto.timingSafeEqual(expected, actual);
}
