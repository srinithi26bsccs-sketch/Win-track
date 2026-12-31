import { isNonEmptyString, validateBody } from './validate.js';

export const validateCreateSkill = validateBody((body) => {
  const errors = [];
  if (!isNonEmptyString(body.name) || body.name.trim().length < 2) {
    errors.push({
      field: 'name',
      message: 'Skill name must be at least 2 characters.',
    });
  } else if (body.name.trim().length > 50) {
    errors.push({
      field: 'name',
      message: 'Skill name must be 50 characters or fewer.',
    });
  }
  return errors;
});
