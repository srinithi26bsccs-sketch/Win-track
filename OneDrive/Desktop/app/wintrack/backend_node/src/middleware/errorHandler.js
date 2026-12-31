/** Structured application error for predictable HTTP error responses. */
export class AppError extends Error {
  constructor(status, code, message, details) {
    super(message);
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

/** 404 handler for unmatched API routes. */
export function notFound(req, res) {
  res.status(404).json({
    error: {
      code: 'NOT_FOUND',
      message: `No route matches ${req.method} ${req.originalUrl}`,
    },
  });
}

/** Centralized error handler — shapes JSON errors consistently. */
// eslint-disable-next-line no-unused-vars
export function errorHandler(error, req, res, next) {
  if (error instanceof SyntaxError && 'body' in error) {
    return res.status(400).json({
      error: {
        code: 'INVALID_JSON',
        message: 'Request body contains malformed JSON.',
      },
    });
  }

  const status = error.status || error.statusCode || 500;
  if (status >= 500) {
    console.error('[API ERROR]', error);
  }

  return res.status(status).json({
    error: {
      code: error.code || 'INTERNAL_ERROR',
      message:
        status >= 500
          ? 'Something went wrong on the server.'
          : error.message || 'Request failed.',
      ...(error.details ? { details: error.details } : {}),
    },
  });
}
