require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  // A slot the engineer can't take (day off, another job...).
  `CREATE TABLE IF NOT EXISTS expert_blocked_slots (
     expert_id  BIGINT      NOT NULL REFERENCES experts (user_id) ON DELETE CASCADE,
     day        DATE        NOT NULL,
     slot       TEXT        NOT NULL,
     created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
     PRIMARY KEY (expert_id, day, slot)
   )`,
  // The visit report, written when the engineer closes the visit.
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS report_diagnosis TEXT',
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS report_steps TEXT',
  "ALTER TABLE visits ADD COLUMN IF NOT EXISTS report_products TEXT[] NOT NULL DEFAULT '{}'",
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS follow_up DATE',
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS reported_at TIMESTAMPTZ',
  // The engineer answers a review.
  'ALTER TABLE expert_reviews ADD COLUMN IF NOT EXISTS reply TEXT',
  'ALTER TABLE expert_reviews ADD COLUMN IF NOT EXISTS replied_at TIMESTAMPTZ',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-12-engineer-tools: engineer calendar, visit reports and review replies ready.');
  } catch (e) {
    console.error('migrate-12-engineer-tools failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
