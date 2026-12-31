import { profileRepository } from '../db/repositories/profile.repository.js';

export const profileController = {
  getMe(req, res) {
    const profile = profileRepository.findByUserId(req.user.id);
    return res.json({ profile });
  },

  updateMe(req, res) {
    const profile = profileRepository.upsertForUser(req.user.id, req.body);
    return res.json({ profile });
  },
};
