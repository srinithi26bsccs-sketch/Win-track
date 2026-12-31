/**
 * In-memory sliding-window rate limiter for protecting auth endpoints.
 */
export function createRateLimiter({
  windowMs = 15 * 60 * 1000,
  maxAttempts = 10,
  message = 'Too many attempts. Please wait a few minutes and try again.',
  keyFn = (req) => req.ip || 'unknown',
} = {}) {
  const buckets = new Map();

  return (req, res, next) => {
    const now = Date.now();
    const key = keyFn(req);
    const cutoff = now - windowMs;

    const timestamps = (buckets.get(key) || []).filter((ts) => ts > cutoff);
    if (timestamps.length >= maxAttempts) {
      const retryAfterSec = Math.ceil((timestamps[0] + windowMs - now) / 1000);
      res.set('Retry-After', String(Math.max(1, retryAfterSec)));
      return res.status(429).json({
        error: {
          code: 'RATE_LIMITED',
          message,
        },
      });
    }

    timestamps.push(now);
    buckets.set(key, timestamps);
    return next();
  };
}

/**
 * Lightweight bot protection: rejects requests that fill a hidden honeypot
 * field (`website` or `honeypot`) or submit an invalid automation trap.
 */
export function botProtection(req, res, next) {
  const body = req.body || {};
  if (
    (typeof body.website === 'string' && body.website.trim().length > 0) ||
    (typeof body.honeypot === 'string' && body.honeypot.trim().length > 0)
  ) {
    return res.status(400).json({
      error: {
        code: 'REQUEST_REJECTED',
        message: 'Unable to process this request.',
      },
    });
  }
  return next();
}
