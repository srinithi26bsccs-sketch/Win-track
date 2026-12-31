import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { profileController } from '../controllers/profile.controller.js';
import { validateUpdateProfile } from '../validation/profile.validation.js';

const router = Router();

router.use(requireAuth);

router.get('/me', profileController.getMe);
router.put('/me', validateUpdateProfile, profileController.updateMe);

export default router;
