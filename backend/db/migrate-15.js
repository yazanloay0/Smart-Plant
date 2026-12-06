// Each engineer's own working hours: the weekdays they work (1 = Monday ...
// 7 = Sunday) and the two-hour windows they take visits in. Safe to run
// more than once.
//
//   node db/migrate-15.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  // Saturday to Thursday; Friday off.
  "ALTER TABLE experts ADD COLUMN IF NOT EXISTS work_days SMALLINT[] NOT NULL DEFAULT '{1,2,3,4,6,7}'",
  `ALTER TABLE experts ADD COLUMN IF NOT EXISTS work_slots TEXT[] NOT NULL
     DEFAULT ARRAY['09:00 – 11:00', '11:00 – 13:00', '13:00 – 15:00', '15:00 – 17:00']`,
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-15: engineer working hours ready.');
  } catch (e) {
    console.error('migrate-15 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
