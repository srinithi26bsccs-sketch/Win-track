import { isNonEmptyString, isValidEmail, validateBody } from './validate.js';

function isStrongPassword(password) {
  if (typeof password !== 'string' || password.length < 8) return false;
  return /[A-Za-z]/.test(password) && /\d/.test(password);
}

export const validateRegister = validateBody((body) => {
  const errors = [];
  if (!isNonEmptyString(body.name) || body.name.trim().length < 2) {
    errors.push({
      field: 'name',
      message: 'Name must be at least 2 characters.',
    });
  }
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  if (!isStrongPassword(body.password)) {
    errors.push({
      field: 'password',
      message:
        'Password must be at least 8 characters and include a letter and a number.',
    });
  }
  if (
    body.confirmPassword !== undefined &&
    body.confirmPassword !== body.password
  ) {
    errors.push({
      field: 'confirmPassword',
      message: 'Password confirmation does not match.',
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

export const validateVerifyEmail = validateBody((body) => {
  const errors = [];
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  if (!isNonEmptyString(body.code)) {
    errors.push({
      field: 'code',
      message: 'Verification code is required.',
    });
  }
  return errors;
});

export const validateResendVerification = validateBody((body) => {
  const errors = [];
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  return errors;
});

export const validateForgotPassword = validateBody((body) => {
  const errors = [];
  if (!isValidEmail(body.email)) {
    errors.push({ field: 'email', message: 'A valid email is required.' });
  }
  return errors;
});

export const validateRefresh = validateBody((body) => {
  const errors = [];
  if (!isNonEmptyString(body.refreshToken)) {
    errors.push({
      field: 'refreshToken',
      message: 'Refresh token is required.',
    });
  }
  return errors;
});
