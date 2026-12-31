import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { achievementsController } from '../controllers/achievements.controller.js';
import {
  validateCreateAchievement,
  validateUpdateAchievement,
} from '../validation/achievement.validation.js';
import { validateUuidParam } from '../validation/validate.js';

const router = Router();
const validateId = validateUuidParam('id');

router.use(requireAuth);

router.get('/', achievementsController.list);
router.post('/', validateCreateAchievement, achievementsController.create);
router.get('/:id', validateId, achievementsController.getById);
router.patch('/:id', validateId, validateUpdateAchievement, achievementsController.update);
router.delete('/:id', validateId, achievementsController.remove);

export default router;
