import { skillRepository } from '../db/repositories/skill.repository.js';
import { ACHIEVEMENT_CATEGORIES } from '../validation/achievement.validation.js';

export const skillsController = {
  list(req, res) {
    const skills = skillRepository.listForOwner(req.user.id);
    res.json({
      skills,
      categories: Array.from(ACHIEVEMENT_CATEGORIES),
    });
  },

  create(req, res) {
    const skill = skillRepository.createCustom(req.user.id, req.body.name);
    res.status(201).json({ skill });
  },

  remove(req, res) {
    const deleted = skillRepository.deleteCustom(req.params.id, req.user.id);
    if (!deleted) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Custom skill not found.' },
      });
    }
    return res.status(204).send();
  },
};
