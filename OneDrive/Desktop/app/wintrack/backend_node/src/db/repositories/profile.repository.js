import { getDb } from '../sqlite.js';

function mapProfile(row, userId) {
  if (!row) {
    return {
      userId,
      roleType: 'student',
      headline: '',
      organization: '',
      departmentOrRole: '',
      location: '',
      bio: '',
      graduationOrExperience: '',
      updatedAt: null,
    };
  }
  return {
    userId: row.user_id,
    roleType: row.role_type,
    headline: row.headline,
    organization: row.organization,
    departmentOrRole: row.department_or_role,
    location: row.location,
    bio: row.bio,
    graduationOrExperience: row.graduation_or_experience,
    updatedAt: row.updated_at,
  };
}

export const profileRepository = {
  findByUserId(userId) {
    const row = getDb()
      .prepare('SELECT * FROM profiles WHERE user_id = ?')
      .get(userId);
    return mapProfile(row, userId);
  },

  upsertForUser(userId, data) {
    const existing = this.findByUserId(userId);
    const next = {
      roleType: data.roleType ?? existing.roleType,
      headline:
        data.headline !== undefined ? data.headline.trim() : existing.headline,
      organization:
        data.organization !== undefined
          ? data.organization.trim()
          : existing.organization,
      departmentOrRole:
        data.departmentOrRole !== undefined
          ? data.departmentOrRole.trim()
          : existing.departmentOrRole,
      location:
        data.location !== undefined ? data.location.trim() : existing.location,
      bio: data.bio !== undefined ? data.bio.trim() : existing.bio,
      graduationOrExperience:
        data.graduationOrExperience !== undefined
          ? data.graduationOrExperience.trim()
          : existing.graduationOrExperience,
    };

    getDb()
      .prepare(
        `INSERT INTO profiles (
           user_id, role_type, headline, organization, department_or_role,
           location, bio, graduation_or_experience
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(user_id) DO UPDATE SET
           role_type = excluded.role_type,
           headline = excluded.headline,
           organization = excluded.organization,
           department_or_role = excluded.department_or_role,
           location = excluded.location,
           bio = excluded.bio,
           graduation_or_experience = excluded.graduation_or_experience,
           updated_at = datetime('now')`,
      )
      .run(
        userId,
        next.roleType,
        next.headline,
        next.organization,
        next.departmentOrRole,
        next.location,
        next.bio,
        next.graduationOrExperience,
      );

    return this.findByUserId(userId);
  },
};
