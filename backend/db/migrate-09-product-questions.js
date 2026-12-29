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
    console.log('migrate-09-product-questions: product questions ready.');
  } catch (e) {
    console.error('migrate-09-product-questions failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
