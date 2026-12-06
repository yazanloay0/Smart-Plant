// One-time update for databases built before order codes came from a
// sequence. Keeps every existing row; safe to run more than once.
//
//   node db/migrate-orders.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

(async () => {
  await db.query('CREATE SEQUENCE IF NOT EXISTS order_code_seq START 1050');
  await db.query(
    "ALTER TABLE orders ALTER COLUMN code SET DEFAULT 'SP-' || nextval('order_code_seq')",
  );
  // Never hand out a code that is already used.
  await db.query(`
    SELECT setval('order_code_seq', GREATEST(1049, COALESCE(
      (SELECT max(substring(code FROM 4)::int) FROM orders WHERE code ~ '^SP-[0-9]+$'), 0)))`);

  // The extra sample orders from seed.sql, if they aren't there yet.
  const { rowCount } = await db.query("SELECT 1 FROM orders WHERE code = 'SP-1043'");
  if (rowCount === 0) {
    const seed = require('fs').readFileSync(require('path').join(__dirname, 'seed.sql'), 'utf8');
    const start = seed.indexOf("-- Other customers' orders");
    const end = seed.indexOf("-- Elena's garden");
    await db.query(`BEGIN; ${seed.slice(start, end)} COMMIT;`);
    console.log('Added the sample orders SP-1040, SP-1043, SP-1044.');
  }
  console.log('Orders table is up to date.');
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
