/**
 * Runs a validator function against `req.body` and either passes to `next()`
 * or responds with 400 VALIDATION_ERROR.
 */
export function validateBody(validator) {
  return (req, res, next) => {
    const errors = validator(req.body || {});
    if (errors.length > 0) {
      return res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: errors[0].message,
          details: errors,
        },
      });
    }
    return next();
  };
}

export function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

export function isValidEmail(value) {
  return (
    typeof value === 'string' &&
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim())
  );
}

export function isValidIsoDate(value) {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value);
}

export function isValidUuid(value) {
  return (
    typeof value === 'string' &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
      value,
    )
  );
}

/** Validates that `req.params[paramName]` is a valid UUID. */
export function validateUuidParam(paramName = 'id') {
  return (req, res, next) => {
    const value = req.params?.[paramName];
    if (!isValidUuid(value)) {
      return res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: `Invalid ${paramName} format.`,
        },
      });
    }
    return next();
  };
}
