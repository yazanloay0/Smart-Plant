const { fail } = require('./util');

const buckets = new Map(); // "name:key" -> { n, until }

function clientIp(req) {
  return (process.env.RENDER && req.get('CF-Connecting-IP')) ||
    req.socket.remoteAddress || 'unknown';
}

/** Counts one try; returns 0 when allowed, else the seconds to wait. */
function hit(name, key, max, minutes) {
  const now = Date.now();
  const id = `${name}:${key}`;
  let b = buckets.get(id);
  if (!b || b.until <= now) {
    b = { n: 0, until: now + minutes * 60_000 };
    buckets.set(id, b);
  }
  b.n += 1;
  return b.n <= max ? 0 : Math.ceil((b.until - now) / 1000);
}

const clear = (name, key) => buckets.delete(`${name}:${key}`);

function tooMany(res, seconds) {
  res.set('Retry-After', String(seconds));
  return fail(res, 429, 'too_many', 'Too many tries. Wait a little and try again.');
}

/** Middleware: at most [max] calls in [minutes] for each key (the address). */
const limit = ({ name, max, minutes, key = clientIp }) => (req, res, next) => {
  const wait = hit(name, key(req), max, minutes);
  return wait ? tooMany(res, wait) : next();
};

function aiLimit(req, res, next) {
  const wait = req.auth
    ? hit('ai-user', req.auth.userId, 40, 60)
    : hit('ai-guest', clientIp(req), 15, 60) || hit('ai-guests', 'all', 300, 60);
  return wait ? tooMany(res, wait) : next();
}

// Forget the finished ones so the map doesn't grow for ever.
setInterval(() => {
  const now = Date.now();
  for (const [id, b] of buckets) if (b.until <= now) buckets.delete(id);
}, 10 * 60_000).unref();

module.exports = { limit, aiLimit, hit, clear, tooMany, clientIp };
