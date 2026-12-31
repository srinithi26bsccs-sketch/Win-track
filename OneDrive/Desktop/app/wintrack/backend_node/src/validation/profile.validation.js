import { validateBody } from './validate.js';

const ALLOWED_ROLES = new Set(['student', 'professional']);

export const validateUpdateProfile = validateBody((body) => {
  const errors = [];
  if (body.roleType !== undefined && !ALLOWED_ROLES.has(body.roleType)) {
    errors.push({
      field: 'roleType',
      message: 'roleType must be student or professional.',
    });
  }
  const stringFields = [
    'headline',
    'organization',
    'departmentOrRole',
    'location',
    'bio',
    'graduationOrExperience',
  ];
  for (const field of stringFields) {
    if (body[field] !== undefined && typeof body[field] !== 'string') {
      errors.push({ field, message: `${field} must be a string.` });
    }
  }
  return errors;
});
