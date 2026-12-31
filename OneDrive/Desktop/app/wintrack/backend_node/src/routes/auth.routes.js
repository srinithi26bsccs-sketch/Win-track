import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { authController } from '../controllers/auth.controller.js';
import {
  validateLogin,
  validateRegister,
} from '../validation/auth.validation.js';

const router = Router();

router.post('/register', validateRegister, authController.register);
router.post('/login', validateLogin, authController.login);
router.get('/me', requireAuth, authController.me);

export default router;
