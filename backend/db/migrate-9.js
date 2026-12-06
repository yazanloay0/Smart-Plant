// Questions and answers on products: a customer asks before buying, the
// company that sells it (or the admin) answers, and everyone sees both.
// Safe to run more than once.
//
//   node db/migrate-9.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  `CREATE TABLE IF NOT EXISTS product_questions (
     id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     product_id  TEXT        NOT NULL REFERENCES products (id) ON DELETE CASCADE,
     user_id     BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     body        TEXT        NOT NULL,
     created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
     answer      TEXT,
     answered_by BIGINT      REFERENCES users (id) ON DELETE SET NULL,
     answered_at TIMESTAMPTZ
   )`,
  'CREATE INDEX IF NOT EXISTS product_questions_product_idx ON product_questions (product_id, created_at DESC)',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-9: product questions ready.');
  } catch (e) {
    console.error('migrate-9 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
