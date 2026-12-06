// Company tools: marking an order ready, and price offers a company asks
// for on its own products (live once the admin approves them).
// Safe to run more than once.
//
//   node db/migrate-11.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  // A company says "our part of this order is packed and ready".
  `CREATE TABLE IF NOT EXISTS order_company_ready (
     order_id    BIGINT      NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
     company_id  BIGINT      NOT NULL REFERENCES companies (id) ON DELETE CASCADE,
     ready_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
     PRIMARY KEY (order_id, company_id)
   )`,
  // A discount on one product for some days; the admin approves it.
  `CREATE TABLE IF NOT EXISTS product_offers (
     id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     company_id  BIGINT      NOT NULL REFERENCES companies (id) ON DELETE CASCADE,
     product_id  TEXT        NOT NULL REFERENCES products (id) ON DELETE CASCADE,
     percent     SMALLINT    NOT NULL CHECK (percent BETWEEN 5 AND 70),
     starts_at   DATE        NOT NULL,
     ends_at     DATE        NOT NULL,
     note        TEXT        NOT NULL DEFAULT '',
     status      TEXT        NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending', 'approved', 'rejected')),
     admin_note  TEXT,
     created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
     decided_at  TIMESTAMPTZ,
     CHECK (starts_at <= ends_at)
   )`,
  'CREATE INDEX IF NOT EXISTS product_offers_product_idx ON product_offers (product_id, status)',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-11: order readiness and company offers ready.');
  } catch (e) {
    console.error('migrate-11 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
