import {
  isNonEmptyString,
  isValidIsoDate,
  validateBody,
} from './validate.js';

export const ACHIEVEMENT_CATEGORIES = new Set([
  'academic',
  'technical',
  'leadership',
  'project',
  'award',
  'certification',
  'community',
  'work',
  'other',
]);

export const validateCreateAchievement = validateBody((body) => {
  const errors = [];
  if (!isNonEmptyString(body.title)) {
    errors.push({ field: 'title', message: 'Title is required.' });
  }
  if (!isValidIsoDate(body.achievedOn)) {
    errors.push({
      field: 'achievedOn',
      message: 'achievedOn must be a YYYY-MM-DD date.',
    });
  }
  if (
    body.category !== undefined &&
    !ACHIEVEMENT_CATEGORIES.has(body.category)
  ) {
    errors.push({ field: 'category', message: 'Invalid achievement category.' });
  }
  if (
    body.skills !== undefined &&
    (!Array.isArray(body.skills) ||
      body.skills.some((s) => typeof s !== 'string' || !s.trim()))
  ) {
    errors.push({
      field: 'skills',
      message: 'skills must be an array of non-empty strings.',
    });
  }
  if (
    body.evidenceReferences !== undefined &&
    (!Array.isArray(body.evidenceReferences) ||
      body.evidenceReferences.some((e) => typeof e !== 'string' || !e.trim()))
  ) {
    errors.push({
      field: 'evidenceReferences',
      message: 'evidenceReferences must be an array of non-empty strings.',
    });
  }
  return errors;
});

export const validateUpdateAchievement = validateBody((body) => {
  const errors = [];
  if (body.title !== undefined && !isNonEmptyString(body.title)) {
    errors.push({ field: 'title', message: 'Title cannot be empty.' });
  }
  if (body.achievedOn !== undefined && !isValidIsoDate(body.achievedOn)) {
    errors.push({
      field: 'achievedOn',
      message: 'achievedOn must be a YYYY-MM-DD date.',
    });
  }
  if (
    body.category !== undefined &&
    !ACHIEVEMENT_CATEGORIES.has(body.category)
  ) {
    errors.push({ field: 'category', message: 'Invalid achievement category.' });
  }
  if (
    body.skills !== undefined &&
    (!Array.isArray(body.skills) ||
      body.skills.some((s) => typeof s !== 'string' || !s.trim()))
  ) {
    errors.push({
      field: 'skills',
      message: 'skills must be an array of non-empty strings.',
    });
  }
  if (
    body.evidenceReferences !== undefined &&
    (!Array.isArray(body.evidenceReferences) ||
      body.evidenceReferences.some((e) => typeof e !== 'string' || !e.trim()))
  ) {
    errors.push({
      field: 'evidenceReferences',
      message: 'evidenceReferences must be an array of non-empty strings.',
    });
  }
  return errors;
});
