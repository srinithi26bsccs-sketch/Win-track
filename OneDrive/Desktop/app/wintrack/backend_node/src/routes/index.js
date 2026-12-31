import { Router } from 'express';

import achievementsRouter from './achievements.routes.js';
import authRouter from './auth.routes.js';
import healthRouter from './health.routes.js';
import profileRouter from './profile.routes.js';
import skillsRouter from './skills.routes.js';

const apiRouter = Router();

apiRouter.use('/health', healthRouter);
apiRouter.use('/auth', authRouter);
apiRouter.use('/profiles', profileRouter);
apiRouter.use('/achievements', achievementsRouter);
apiRouter.use('/skills', skillsRouter);

export default apiRouter;
