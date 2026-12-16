// Request timing for the SmartPlant backend.
//
// Every response is measured, the slow ones are logged once, and /metrics
// reports rolling latency percentiles so the app can be checked from a phone
// or the web without a profiler attached.

const SAMPLE_SIZE = 400;
const SLOW_MS = Number(process.env.SLOW_REQUEST_MS) || 500;

const samples = [];
const counters = {
  requests: 0,
  errors: 0,
  slow: 0,
  bytes: 0,
};

function label(req) {
  const path = (req.baseUrl || '') + (req.path || '/');
  return `${req.method} ${path}`;
}

function record(req, res, startNs) {
  const ms = Number(process.hrtime.bigint() - startNs) / 1e6;
  const ok = res.statusCode < 500;
  counters.requests += 1;
  counters.bytes += Number(res.getHeader('content-length')) || 0;
  if (!ok) counters.errors += 1;
  if (ms >= SLOW_MS) {
    counters.slow += 1;
    console.warn(`[slow] ${label(req)} ${res.statusCode} ${ms.toFixed(0)}ms`);
  }

  samples.push(ms);
  if (samples.length > SAMPLE_SIZE) samples.shift();
}

function percentile(sorted, p) {
  if (sorted.length === 0) return 0;
  const index = Math.min(
    sorted.length - 1,
    Math.floor((sorted.length - 1) * p),
  );
  return sorted[index];
}

function average(values) {
  if (values.length === 0) return 0;
  return values.reduce((sum, value) => sum + value, 0) / values.length;
}

function snapshot() {
  const sorted = [...samples].sort((a, b) => a - b);
  const memory = process.memoryUsage();
  return {
    uptimeSeconds: Math.round(process.uptime()),
    requests: counters.requests,
    errors: counters.errors,
    slow: counters.slow,
    slowThresholdMs: SLOW_MS,
    responseBytes: counters.bytes,
    window: samples.length,
    latencyMs: {
      average: Number(average(samples).toFixed(1)),
      p50: Number(percentile(sorted, 0.5).toFixed(1)),
      p95: Number(percentile(sorted, 0.95).toFixed(1)),
      p99: Number(percentile(sorted, 0.99).toFixed(1)),
      worst: Number(percentile(sorted, 1).toFixed(1)),
    },
    memoryMb: {
      rss: Math.round(memory.rss / 1048576),
      heapUsed: Math.round(memory.heapUsed / 1048576),
    },
  };
}

// Express middleware: adds X-Response-Time to the response and records the
// timing. The header is set just before the headers go out, so it is always
// present even though the duration is only known at the end.
function middleware(req, res, next) {
  const startNs = process.hrtime.bigint();
  const writeHead = res.writeHead;
  res.writeHead = function writeHeadTimed(...args) {
    if (!res.headersSent) {
      const ms = Number(process.hrtime.bigint() - startNs) / 1e6;
      res.setHeader('X-Response-Time', `${ms.toFixed(1)}ms`);
    }
    return writeHead.apply(this, args);
  };
  res.on('finish', () => record(req, res, startNs));
  next();
}

module.exports = { middleware, snapshot };
