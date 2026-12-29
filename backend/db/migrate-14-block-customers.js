require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  'ALTER TABLE users ADD COLUMN IF NOT EXISTS blocked BOOLEAN NOT NULL DEFAULT false',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-14-block-customers: blocking customers ready.');
  } catch (e) {
    console.error('migrate-14-block-customers failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
