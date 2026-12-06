// Admin tools for people: the admin can block a customer (they can't sign
// in until unblocked). Safe to run more than once.
//
//   node db/migrate-14.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  'ALTER TABLE users ADD COLUMN IF NOT EXISTS blocked BOOLEAN NOT NULL DEFAULT false',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-14: blocking customers ready.');
  } catch (e) {
    console.error('migrate-14 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
