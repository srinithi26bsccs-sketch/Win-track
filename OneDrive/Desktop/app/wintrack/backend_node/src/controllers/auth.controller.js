import crypto from 'node:crypto';

import { hashPassword, verifyPassword } from '../auth/password.js';
import { signToken } from '../auth/token.js';
import { config } from '../config.js';
import { sessionRepository } from '../db/repositories/session.repository.js';
import { userRepository } from '../db/repositories/user.repository.js';

const ACCESS_TOKEN_TTL_SECONDS = 15 * 60; // 15 minutes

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

function issueSessionTokens(user, req) {
  const { session, refreshToken } = sessionRepository.create({
    userId: user.id,
    userAgent: req.headers['user-agent'] || '',
  });
  const token = signToken(
    { sub: user.id, email: user.email, sid: session.id },
    ACCESS_TOKEN_TTL_SECONDS,
  );
  return { token, refreshToken, sessionId: session.id };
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

    const tokens = issueSessionTokens(user, req);
    return res.status(201).json({
      ...tokens,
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
    if (!user || !user.isActive || !verifyPassword(password, user.passwordHash)) {
      // Safe generic error: never disclose whether the email exists.
      return res.status(401).json({
        error: {
          code: 'INVALID_CREDENTIALS',
          message: 'Invalid email or password.',
        },
      });
    }

    const tokens = issueSessionTokens(user, req);
    return res.json({
      ...tokens,
      user: sanitizeUser(user),
    });
  },

  refresh(req, res) {
    const { refreshToken } = req.body;
    const session = sessionRepository.findValidByRefreshToken(refreshToken);
    if (!session) {
      return res.status(401).json({
        error: {
          code: 'INVALID_SESSION',
          message: 'Session has expired. Please log in again.',
        },
      });
    }

    const user = userRepository.findById(session.userId);
    if (!user || !user.isActive) {
      sessionRepository.revokeById(session.id);
      return res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Session is no longer valid.',
        },
      });
    }

    sessionRepository.revokeById(session.id);
    const tokens = issueSessionTokens(user, req);
    return res.json({
      ...tokens,
      user: sanitizeUser(user),
    });
  },

  logout(req, res) {
    const refreshToken = req.body?.refreshToken;
    if (typeof refreshToken === 'string' && refreshToken.trim().length > 0) {
      sessionRepository.revokeByRefreshToken(refreshToken);
    }
    return res.json({ loggedOut: true });
  },

  forgotPassword(_req, res) {
    // Safe generic response: never reveals whether an account exists.
    return res.json({
      sent: true,
      message:
        'If an account exists for that email, password reset instructions have been sent.',
    });
  },

  me(req, res) {
    return res.json({ user: req.user });
  },
};
