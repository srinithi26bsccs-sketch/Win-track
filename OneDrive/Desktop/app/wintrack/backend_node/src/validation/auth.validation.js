import { isNonEmptyString, isValidEmail, validateBody } from './validate.js';

export const validateRegister = validateBody((body) => {
  const errors = [];
  if (!isNonEmptyString(body.name)) {
    errors.push({ field: 'name', message: 'Name is required.' });
  }
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  if (typeof body.password !== 'string' || body.password.length < 8) {
    errors.push({
      field: 'password',
      message: 'Password must be at least 8 characters.',
    });
  }
  return errors;
});

export const validateLogin = validateBody((body) => {
  const errors = [];
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  if (!isNonEmptyString(body.password)) {
    errors.push({ field: 'password', message: 'Password is required.' });
  }
  return errors;
});
