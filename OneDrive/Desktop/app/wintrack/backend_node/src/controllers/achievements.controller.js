import { achievementRepository } from '../db/repositories/achievement.repository.js';

export const achievementsController = {
  list(req, res) {
    const includeArchived = req.query.includeArchived === 'true';
    const items = achievementRepository.listByOwner(req.user.id, {
      includeArchived,
    });
    res.json({ items });
  },

  getById(req, res) {
    const item = achievementRepository.findByIdForOwner(
      req.params.id,
      req.user.id,
    );
    if (!item) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Achievement not found.' },
      });
    }
    return res.json({ item });
  },

  create(req, res) {
    const item = achievementRepository.create(req.user.id, req.body);
    return res.status(201).json({ item });
  },

  update(req, res) {
    const item = achievementRepository.updateForOwner(
      req.params.id,
      req.user.id,
      req.body,
    );
    if (!item) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Achievement not found.' },
      });
    }
    return res.json({ item });
  },

  remove(req, res) {
    const deleted = achievementRepository.deleteForOwner(
      req.params.id,
      req.user.id,
    );
    if (!deleted) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Achievement not found.' },
      });
    }
    return res.status(204).send();
  },
};
