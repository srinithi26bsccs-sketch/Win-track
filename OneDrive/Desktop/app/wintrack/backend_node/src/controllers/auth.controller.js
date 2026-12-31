import { hashPassword, verifyPassword } from '../auth/password.js';
import { signToken } from '../auth/token.js';
import { userRepository } from '../db/repositories/user.repository.js';

function sanitizeUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    createdAt: user.createdAt,
  };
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

    const user = userRepository.create({
      name,
      email,
      passwordHash: hashPassword(password),
    });

    const token = signToken({ sub: user.id, email: user.email });
    return res.status(201).json({
      token,
      user: sanitizeUser(user),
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
