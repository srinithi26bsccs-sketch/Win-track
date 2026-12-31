import crypto from 'node:crypto';

import { hashPassword, verifyPassword } from '../auth/password.js';
import { signToken } from '../auth/token.js';
import { config } from '../config.js';
import { userRepository } from '../db/repositories/user.repository.js';

function sanitizeUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    emailVerified: Boolean(user.emailVerified),
    createdAt: user.createdAt,
  };
}

function generateVerification() {
  const code = String(crypto.randomInt(100000, 1000000));
  const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString();
  return { code, expiresAt };
}

export const authController = {
  register(req, res) {
    const { name, email, password } = req.body;
    const existing = userRepository.findByEmail(email);
    if (existing) {
      return res.status(409).json({
        error: {
          code: 'EMAIL_EXISTS',
          message: 'An account with this email already exists.',
        },
      });
    }

    const { code, expiresAt } = generateVerification();
    const user = userRepository.create({
      name,
      email,
      passwordHash: hashPassword(password),
      verificationCode: code,
      verificationExpiresAt: expiresAt,
    });

    const token = signToken({ sub: user.id, email: user.email });
    return res.status(201).json({
      token,
      user: sanitizeUser(user),
      verificationRequired: true,
      ...(config.nodeEnv !== 'production' ? { devVerificationCode: code } : {}),
    });
  },

  verifyEmail(req, res) {
    const { email, code } = req.body;
    const user = userRepository.findByEmail(email);
    if (!user) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Account not found.' },
      });
    }
    if (user.emailVerified) {
      return res.json({ user: sanitizeUser(user), verified: true });
    }
    if (
      !user.verificationCode ||
      user.verificationCode !== String(code).trim()
    ) {
      return res.status(400).json({
        error: {
          code: 'INVALID_VERIFICATION_CODE',
          message: 'Verification code is invalid.',
        },
      });
    }
    if (
      user.verificationExpiresAt &&
      Date.parse(user.verificationExpiresAt) < Date.now()
    ) {
      return res.status(400).json({
        error: {
          code: 'VERIFICATION_EXPIRED',
          message: 'Verification code has expired. Request a new code.',
        },
      });
    }

    const updated = userRepository.markEmailVerified(user.id);
    return res.json({ user: sanitizeUser(updated), verified: true });
  },

  resendVerification(req, res) {
    const { email } = req.body;
    const user = userRepository.findByEmail(email);
    if (!user) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Account not found.' },
      });
    }
    if (user.emailVerified) {
      return res.json({ user: sanitizeUser(user), verified: true });
    }

    const { code, expiresAt } = generateVerification();
    userRepository.updateVerificationCode(user.id, code, expiresAt);
    return res.json({
      sent: true,
      ...(config.nodeEnv !== 'production' ? { devVerificationCode: code } : {}),
    });
  },

  login(req, res) {
    const { email, password } = req.body;
    const user = userRepository.findByEmail(email);
    if (!user || !verifyPassword(password, user.passwordHash)) {
      return res.status(401).json({
        error: {
          code: 'INVALID_CREDENTIALS',
          message: 'Invalid email or password.',
        },
      });
    }

    const token = signToken({ sub: user.id, email: user.email });
    return res.json({
      token,
      user: sanitizeUser(user),
    });
  },

  me(req, res) {
    return res.json({ user: req.user });
  },
};
