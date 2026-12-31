import { Router } from 'express';

import { requireAuth } from '../auth/auth.middleware.js';
import { skillsController } from '../controllers/skills.controller.js';
import { validateCreateSkill } from '../validation/skill.validation.js';
import { validateUuidParam } from '../validation/validate.js';

const router = Router();

router.use(requireAuth);

router.get('/', skillsController.list);
router.post('/', validateCreateSkill, skillsController.create);
router.delete('/:id', validateUuidParam('id'), skillsController.remove);

export default router;
