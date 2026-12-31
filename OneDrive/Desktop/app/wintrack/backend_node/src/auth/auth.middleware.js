import { verifyToken } from './token.js';
import { userRepository } from '../db/repositories/user.repository.js';

/**
 * Express middleware that requires a valid Bearer token and attaches
 * `req.user` (without passwordHash) for downstream controllers.
 */
export function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({
      error: {
        code: 'UNAUTHORIZED',
        message: 'Authentication token is required.',
      },
    });
  }

  const payload = verifyToken(token);
  if (!payload?.sub) {
    return res.status(401).json({
      error: {
        code: 'INVALID_TOKEN',
        message: 'Authentication token is invalid or expired.',
      },
    });
  }

  const user = userRepository.findById(payload.sub);
  if (!user || !user.isActive) {
    return res.status(401).json({
      error: {
        code: 'UNAUTHORIZED',
        message: 'User account not found or inactive.',
      },
    });
  }

  req.user = {
    id: user.id,
    name: user.name,
    email: user.email,
  };
  return next();
}
