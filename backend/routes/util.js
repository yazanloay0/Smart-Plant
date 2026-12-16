// Small helpers shared by the route files.

const db = require('../db');

/** Error answer: { code, detail }. The app turns `code` into a sentence. */
function fail(res, status, code, detail) {
  return res.status(status).json({ code, detail: detail || code });
}

/** Thrown inside a handler to answer with a clean error. */
class Refuse extends Error {
  constructor(status, code, detail) {
    super(detail || code);
    Object.assign(this, { status, code, detail: detail || code });
  }
}

/**
 * Wraps an async handler: a Refuse becomes its error answer, anything else
 * is logged and answered as 503 'db_down'.
 */
const handle = (label, fn) => async (req, res) => {
  try {
    return await fn(req, res);
  } catch (error) {
    if (error instanceof Refuse) return fail(res, error.status, error.code, error.detail);
    console.error(`${label} failed:`, error.message);
    return fail(res, 503, 'db_down', 'The server could not reach the database.');
  }
};

/** Runs [work(client)] in one transaction; rolls back on any error. */
async function transaction(work) {
  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');
    const result = await work(client);
    await client.query('COMMIT');
    return result;
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
}

const str = (v) => (typeof v === 'string' ? v.trim() : '');
const num = (v) => (v === null || v === undefined || v === '' ? null : Number(v));

module.exports = { fail, Refuse, handle, transaction, str, num };
