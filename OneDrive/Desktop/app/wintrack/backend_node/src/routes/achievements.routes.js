import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { achievementsController } from '../controllers/achievements.controller.js';
import {
  validateCreateAchievement,
  validateUpdateAchievement,
} from '../validation/achievement.validation.js';

const router = Router();

router.use(requireAuth);

router.get('/', achievementsController.list);
router.post('/', validateCreateAchievement, achievementsController.create);
router.get('/:id', achievementsController.getById);
router.patch('/:id', validateUpdateAchievement, achievementsController.update);
router.delete('/:id', achievementsController.remove);

export default router;
