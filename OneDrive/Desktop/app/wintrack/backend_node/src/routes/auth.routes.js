import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { authController } from '../controllers/auth.controller.js';
import {
  botProtection,
  createRateLimiter,
} from '../middleware/rateLimit.js';
import {
  validateForgotPassword,
  validateLogin,
  validateRefresh,
  validateRegister,
  validateResendVerification,
  validateVerifyEmail,
} from '../validation/auth.validation.js';

const router = Router();

const authRateLimiter = createRateLimiter({
  windowMs: 15 * 60 * 1000,
  maxAttempts: 20,
  keyFn: (req) => `${req.ip || 'local'}:${(req.body?.email || '').toLowerCase()}`,
});

router.post(
  '/register',
  botProtection,
  authRateLimiter,
  validateRegister,
  authController.register,
);
router.post('/verify-email', validateVerifyEmail, authController.verifyEmail);
router.post(
  '/resend-verification',
  authRateLimiter,
  validateResendVerification,
  authController.resendVerification,
);
router.post(
  '/login',
  botProtection,
  authRateLimiter,
  validateLogin,
  authController.login,
);
router.post('/refresh', validateRefresh, authController.refresh);
router.post('/logout', authController.logout);
router.post(
  '/forgot-password',
  botProtection,
  authRateLimiter,
  validateForgotPassword,
  authController.forgotPassword,
);
router.get('/me', requireAuth, authController.me);

export default router;
