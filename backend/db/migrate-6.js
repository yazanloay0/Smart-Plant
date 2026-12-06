// Posts and company pages:
//  - posts: companies and engineers share updates (text and a photo) that
//    customers see on the home page and on the company's page,
//  - companies get a bio and an address for their public page,
//  - logins for Agricare (Sabi) and Agrimatco (Miqdadi),
//  - the two leftover demo companies (no products for sale) are removed.
// Safe to run more than once.
//
//   node db/migrate-6.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const bcrypt = require('bcryptjs');
const db = require('./index');

const steps = [
  `CREATE TABLE IF NOT EXISTS posts (
     id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     company_id BIGINT      REFERENCES companies (id) ON DELETE CASCADE,
     body       TEXT        NOT NULL,
     image_url  TEXT,
     created_at TIMESTAMPTZ NOT NULL DEFAULT now()
   )`,
  'CREATE INDEX IF NOT EXISTS posts_created_idx ON posts (created_at DESC)',
  'CREATE INDEX IF NOT EXISTS posts_company_idx ON posts (company_id, created_at DESC)',
  'ALTER TABLE companies ADD COLUMN IF NOT EXISTS about TEXT',
  'ALTER TABLE companies ADD COLUMN IF NOT EXISTS address TEXT',
];

// Demo logins for the two real companies that had none.
const LOGINS = [
  { email: 'sabi@smartplant.com', name: 'Agricare', company: 'Agricare – شركة السبع انترناشيونال' },
  { email: 'miqdadi@smartplant.com', name: 'Agrimatco Palestine', company: 'Agrimatco Palestine – مقدادي' },
];

// What each company says about itself (from its own page).
const ABOUT = {
  'مشتل عرفة – نابلس': ['جميع أنواع الزهور والورود والأشتال والأشجار المثمرة، وتنسيق حدائق.', 'نابلس، شارع فيصل، بجانب المجمع الشرقي'],
  'Agricare – شركة السبع انترناشيونال': ['الرائدة في فلسطين في استيراد وتسويق وتوزيع المدخلات الزراعية، بشراكات مع منتجين عالميين مرموقين.', 'قلقيلية، شارع السبع'],
  'Agrimatco Palestine – مقدادي': ['بذور وأسمدة ومبيدات وأدوات زراعية احترافية.', ''],
  'شركة يو اف (YF) للمواد الزراعية': ['مواد زراعية وأسمدة وماكينات رش.', 'طولكرم، شارع نابلس'],
  'محلات خلفة للمواد الزراعية وتنسيق الحدائق': ['منذ عام 1977 نرافق المزارع بخبرة راسخة: أجود الأدوية الزراعية والأسمدة والبذور.', 'نابلس، أرض الغزالية مقابل الغرفة التجارية · فرع دوار الحسبة'],
};

(async () => {
  for (const sql of steps) await db.query(sql);

  const hash = await bcrypt.hash('Vendor@123', 10);
  for (const l of LOGINS) {
    const { rows: [c] } = await db.query('SELECT id, user_id FROM companies WHERE name = $1', [l.company]);
    if (!c || c.user_id) continue;
    let { rows: [u] } = await db.query('SELECT id FROM users WHERE lower(email) = $1', [l.email]);
    if (!u) {
      ({ rows: [u] } = await db.query(
        `INSERT INTO users (email, password_hash, full_name, role)
         VALUES ($1, $2, $3, 'vendor') RETURNING id`, [l.email, hash, l.name]));
    }
    await db.query('UPDATE companies SET user_id = $1 WHERE id = $2', [u.id, c.id]);
    console.log('Login:', l.email, '→', l.company);
  }

  for (const [name, [about, address]] of Object.entries(ABOUT)) {
    await db.query(
      `UPDATE companies SET about = COALESCE(about, $2), address = COALESCE(address, NULLIF($3, ''))
       WHERE name = $1`, [name, about, address]);
  }

  // Leftover demo companies: drop their old products that no bill uses, then
  // the company itself once nothing points to it.
  for (const name of ['Flora Botanics', 'Desert Bloom Co.']) {
    const { rows: [c] } = await db.query('SELECT id FROM companies WHERE name = $1', [name]);
    if (!c) continue;
    await db.query(
      `DELETE FROM products p WHERE p.company_id = $1 AND p.archived
         AND NOT EXISTS (SELECT 1 FROM order_items i WHERE i.product_id = p.id)`, [c.id]);
    const { rowCount } = await db.query(
      `DELETE FROM companies c WHERE c.id = $1 AND c.user_id IS NULL
         AND NOT EXISTS (SELECT 1 FROM products p WHERE p.company_id = c.id)`, [c.id]);
    console.log(rowCount ? `Removed ${name}` : `Kept ${name} (old bills still use its products)`);
  }
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
