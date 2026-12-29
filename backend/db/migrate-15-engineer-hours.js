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
    console.log('migrate-15-engineer-hours: engineer working hours ready.');
  } catch (e) {
    console.error('migrate-15-engineer-hours failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
