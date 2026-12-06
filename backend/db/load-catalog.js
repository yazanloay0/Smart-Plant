// Loads catalog.json (the real store) into the database:
//  - the five companies (renames the demo ones that have accounts),
//  - every product, with its Arabic name, kinds, care and photo,
//  - old sample products are archived: gone from the store, kept on old bills,
//  - the made-up sample customers (@example.com) are removed,
//  - offers in shekels.
// Writes a backup of what it changes first (db/backups/). Safe to run again.
//
//   node db/load-catalog.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const fs = require('fs');
const path = require('path');
const db = require('./index');

const catalog = JSON.parse(fs.readFileSync(path.join(__dirname, 'catalog.json'), 'utf8'));
const PHOTOS = path.join(__dirname, '..', '..', 'assets', 'images', 'catalog');

// Demo companies we rename, for the two that have no account.
const OLD_NAMES = {
  sabi: ['السبع – Sabi International', 'المستلزمات الزراعية الحديثة', 'Plant Care Essentials'],
  miqdadi: ['مقدادي', 'بذور وأدوات الأرض', 'Urban Jungle Co.'],
};

// Taken out of the store on request ("نبات" was a test product).
const REMOVE = ['product-d59e'];

// A few prices that dropped (old price), so the store has offers on products.
const SALE = {
  'monstera': 80, 'olive-nabali-mohassan': 50, 'tool-pruning-shears': 60,
  'npk-20-20-20': 55, 'pot-hebron-painted': 75,
};

/** A photo if we have one, else an icon by kind. */
function imageFor(p) {
  for (const ext of ['.jpg', '.png', '.webp']) {
    if (fs.existsSync(path.join(PHOTOS, p.id + ext))) return `assets/images/catalog/${p.id}${ext}`;
  }
  const c = p.categories;
  if (c.includes('seeds')) return 'icon:seed';
  if (c.includes('ceramics')) return 'icon:pot';
  if (c.includes('tools')) return 'icon:tool';
  if (c.includes('fertilizers')) return 'icon:bag';
  if (c.includes('treatments')) return 'icon:spray';
  if (c.includes('trees')) return 'icon:tree';
  return 'icon:plant';
}

async function backup(client) {
  const dir = path.join(__dirname, 'backups');
  fs.mkdirSync(dir, { recursive: true });
  const dump = {};
  for (const t of ['companies', 'products', 'product_categories', 'coupons']) {
    dump[t] = (await client.query(`SELECT * FROM ${t}`)).rows;
  }
  const fake = "SELECT id FROM users WHERE email LIKE '%@example.com'";
  dump.fake_users = (await client.query(`SELECT * FROM users WHERE id IN (${fake})`)).rows;
  dump.fake_orders = (await client.query(`SELECT * FROM orders WHERE customer_id IN (${fake})`)).rows;
  dump.fake_order_items = (await client.query(
    `SELECT * FROM order_items WHERE order_id IN (SELECT id FROM orders WHERE customer_id IN (${fake}))`)).rows;
  dump.fake_reviews = (await client.query(`SELECT * FROM product_reviews WHERE user_id IN (${fake})`)).rows;
  dump.fake_visits = (await client.query(`SELECT * FROM visits WHERE customer_id IN (${fake})`)).rows;
  dump.fake_messages = (await client.query(`SELECT * FROM chat_messages WHERE sender_id IN (${fake})`)).rows;
  const file = path.join(dir, `before-catalog-${new Date().toISOString().replace(/[:.]/g, '-')}.json`);
  fs.writeFileSync(file, JSON.stringify(dump, null, 1));
  return file;
}

(async () => {
  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');
    const file = await backup(client);

    // ── companies ──
    const companyId = {};
    for (const [key, c] of Object.entries(catalog.companies)) {
      let row = null;
      if (c.email) {
        row = (await client.query(
          'SELECT c.id FROM companies c JOIN users u ON u.id = c.user_id WHERE u.email = $1', [c.email])).rows[0];
      }
      row = row || (await client.query('SELECT id FROM companies WHERE name = $1', [c.name])).rows[0];
      for (const old of OLD_NAMES[key] || []) {
        row = row || (await client.query('SELECT id FROM companies WHERE name = $1', [old])).rows[0];
      }
      if (row) {
        await client.query(
          `UPDATE companies SET name = $2, city = $3, phone = $4, logo_url = $5, approved = true
           WHERE id = $1`, [row.id, c.name, c.city, c.phone || null, c.logo || null]);
      } else {
        row = (await client.query(
          `INSERT INTO companies (name, city, phone, logo_url, approved)
           VALUES ($1, $2, $3, $4, true) RETURNING id`,
          [c.name, c.city, c.phone || null, c.logo || null])).rows[0];
      }
      companyId[key] = row.id;
    }

    // ── products ──
    const ids = [];
    for (const p of catalog.products) {
      ids.push(p.id);
      const care = p.care || {};
      await client.query(
        `INSERT INTO products (id, company_id, name, name_ar, description_en, description_ar,
                               image_asset, price, old_price, badge_label, stock, approved, archived,
                               light, water_every_days, difficulty, pet_safe, treats)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $17, NOT $17, $12, $13, $14, $15, $16)
         ON CONFLICT (id) DO UPDATE SET
           company_id = EXCLUDED.company_id, name = EXCLUDED.name, name_ar = EXCLUDED.name_ar,
           description_en = EXCLUDED.description_en, description_ar = EXCLUDED.description_ar,
           image_asset = EXCLUDED.image_asset, price = EXCLUDED.price, old_price = EXCLUDED.old_price,
           badge_label = EXCLUDED.badge_label, stock = EXCLUDED.stock,
           approved = EXCLUDED.approved, archived = EXCLUDED.archived,
           light = EXCLUDED.light, water_every_days = EXCLUDED.water_every_days,
           difficulty = EXCLUDED.difficulty, pet_safe = EXCLUDED.pet_safe, treats = EXCLUDED.treats`,
        [p.id, companyId[p.company], p.name_en, p.name_ar, p.desc_en, p.desc_ar, imageFor(p),
          p.price, SALE[p.id] ?? null, p.badge, p.stock,
          care.light ?? null, care.water ?? null, care.difficulty ?? null, care.pet_safe ?? null,
          p.treats,
          // Only products with a real photo are sold; the rest wait in the
          // catalog until they get one.
          !imageFor(p).startsWith('icon:')],
      );
      await client.query('DELETE FROM product_categories WHERE product_id = $1', [p.id]);
      for (const cat of p.categories) {
        await client.query(
          'INSERT INTO product_categories (product_id, category) VALUES ($1, $2)', [p.id, cat]);
      }
    }

    // Old sample products leave the store (kept for old bills). Products a
    // company added itself ('product-...') stay.
    const archived = await client.query(
      `UPDATE products SET archived = true, approved = false
       WHERE NOT archived AND ((NOT (id = ANY($1)) AND id NOT LIKE 'product-%') OR id = ANY($2))
       RETURNING id`, [ids, REMOVE]);

    // Companies left with no products and no account (renamed or replaced).
    const emptied = await client.query(
      `DELETE FROM companies c WHERE c.user_id IS NULL
         AND NOT EXISTS (SELECT 1 FROM products p WHERE p.company_id = c.id)
         AND NOT (c.id = ANY($1)) RETURNING name`, [Object.values(companyId)]);

    // ── the made-up sample customers ──
    const fake = "SELECT id FROM users WHERE email LIKE '%@example.com'";
    await client.query(`DELETE FROM chat_messages WHERE sender_id IN (${fake})`);
    await client.query(`DELETE FROM visits WHERE customer_id IN (${fake})`);
    await client.query(
      `DELETE FROM order_items WHERE order_id IN (SELECT id FROM orders WHERE customer_id IN (${fake}))`);
    await client.query(`DELETE FROM orders WHERE customer_id IN (${fake})`);
    const gone = await client.query(`DELETE FROM users WHERE id IN (${fake}) RETURNING email`);

    // ── offers in shekels ──
    await client.query(
      `UPDATE coupons SET amount = 20, min_subtotal = 100,
         title_en = '₪20 off your first order over ₪100',
         title_ar = 'خصم ₪20 على أول طلب إلك فوق ₪100' WHERE code = 'WELCOME5'`);
    await client.query(
      `UPDATE coupons SET min_subtotal = 250,
         title_en = '15% off orders over ₪250',
         title_ar = 'خصم 15% على الطلب فوق ₪250' WHERE code = 'BALCONY15'`);

    await client.query('COMMIT');
    console.log('Backup:', file);
    console.log('Companies:', Object.values(catalog.companies).map((c) => c.name).join(' | '));
    const hidden = catalog.products.filter((p) => imageFor(p).startsWith('icon:')).map((p) => p.id);
    console.log('Hidden until they get a photo:', hidden.length);
    console.log('Products loaded:', ids.length,
      '| with photo:', catalog.products.filter((p) => imageFor(p).startsWith('assets/')).length);
    console.log('Archived old products:', archived.rows.map((r) => r.id).join(', ') || 'none');
    console.log('Removed empty companies:', emptied.rows.map((r) => r.name).join(', ') || 'none');
    console.log('Removed sample customers:', gone.rows.map((r) => r.email).join(', ') || 'none');
  } catch (e) {
    await client.query('ROLLBACK');
    console.error('Nothing changed:', e.message);
    process.exitCode = 1;
  } finally {
    client.release();
    await db.pool.end();
  }
})();
