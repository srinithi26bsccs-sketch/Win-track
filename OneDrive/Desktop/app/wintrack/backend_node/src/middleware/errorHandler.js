/** 404 handler for unmatched API routes. */
export function notFound(req, res) {
  res.status(404).json({
    error: {
      code: 'NOT_FOUND',
      message: `No route matches ${req.method} ${req.originalUrl}`,
    },
  });
}

/** Centralized error handler — keeps route handlers free of repeated try/catch shaping. */
// eslint-disable-next-line no-unused-vars
export function errorHandler(error, req, res, next) {
  const status = error.status || error.statusCode || 500;
  if (status >= 500) {
    console.error('[API ERROR]', error);
  }
  res.status(status).json({
    error: {
      code: error.code || 'INTERNAL_ERROR',
      message:
        status >= 500
          ? 'Something went wrong on the server.'
          : error.message || 'Request failed.',
    },
  });
}
