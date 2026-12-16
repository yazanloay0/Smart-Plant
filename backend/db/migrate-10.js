// Complaints and feedback to the admin, and where each company is on the map.
// Safe to run more than once.
//
//   node db/migrate-10.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  `CREATE TABLE IF NOT EXISTS feedback (
     id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     user_id     BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     kind        TEXT        NOT NULL CHECK (kind IN ('complaint', 'suggestion', 'praise')),
     subject     TEXT        NOT NULL,
     body        TEXT        NOT NULL,
     order_id    TEXT,
     created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
     reply       TEXT,
     replied_by  BIGINT      REFERENCES users (id) ON DELETE SET NULL,
     replied_at  TIMESTAMPTZ,
     closed      BOOLEAN     NOT NULL DEFAULT false
   )`,
  'CREATE INDEX IF NOT EXISTS feedback_user_idx ON feedback (user_id, created_at DESC)',
  'ALTER TABLE companies ADD COLUMN IF NOT EXISTS lat DOUBLE PRECISION',
  'ALTER TABLE companies ADD COLUMN IF NOT EXISTS lng DOUBLE PRECISION',
  // Rough pins for the companies we already have, from their addresses.
  // Each company can move its own pin from its profile.
  ...[
    ['مشتل عرفة – نابلس', 32.2228, 35.2712],
    ['محلات خلفة للمواد الزراعية وتنسيق الحدائق', 32.2219, 35.2610],
    ['شركة يو اف (YF) للمواد الزراعية', 32.3125, 35.0390],
    ['Flora Botanics', 31.9050, 35.2050],
    ['Agricare – شركة السبع انترناشيونال', 32.1897, 34.9760],
  ].map(([name, lat, lng]) => ({
    text: 'UPDATE companies SET lat = $2, lng = $3 WHERE name = $1 AND lat IS NULL',
    values: [name, lat, lng],
  })),
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-10: feedback and company locations ready.');
  } catch (e) {
    console.error('migrate-10 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
