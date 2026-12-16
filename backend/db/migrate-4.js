// Offers that make sense: each has a start and an end day, a "first order
// only" option, and they apply on their own at checkout (no codes to type).
// Also fixes the sample offers (the olive season ends with November, and
// the welcome offer is for a first order). Keeps every row; safe to run more
// than once.
//
//   node db/migrate-4.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  'ALTER TABLE coupons ADD COLUMN IF NOT EXISTS starts_at DATE NOT NULL DEFAULT current_date',
  'ALTER TABLE coupons ADD COLUMN IF NOT EXISTS first_order_only BOOLEAN NOT NULL DEFAULT false',
  `DO $$ BEGIN
     IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'coupons_dates_check') THEN
       ALTER TABLE coupons ADD CONSTRAINT coupons_dates_check CHECK (starts_at <= expires_at);
     END IF;
   END $$`,
  // The sample offers, made sensible.
  `UPDATE coupons SET starts_at = '2026-10-01', expires_at = '2026-11-30',
     title_en = '10% off during the olive harvest',
     title_ar = 'خصم 10% بموسم قطف الزيتون'
   WHERE code = 'OLIVE10'`,
  `UPDATE coupons SET starts_at = '2026-01-01', first_order_only = true,
     title_en = '$5 off your first order over $30',
     title_ar = '5$ خصم على أول طلب إلك فوق 30$'
   WHERE code = 'WELCOME5'`,
  `UPDATE coupons SET starts_at = '2026-11-01',
     title_en = '15% off orders over $60',
     title_ar = 'خصم 15% على الطلب فوق 60$'
   WHERE code = 'BALCONY15'`,
];

(async () => {
  for (const sql of steps) await db.query(sql);
  const { rows } = await db.query(
    `SELECT code, starts_at::text, expires_at::text, first_order_only
     FROM coupons ORDER BY starts_at`);
  console.log('Offers:');
  for (const r of rows) {
    console.log(`  ${r.code.padEnd(12)} ${r.starts_at} → ${r.expires_at}${r.first_order_only ? '  (first order)' : ''}`);
  }
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
