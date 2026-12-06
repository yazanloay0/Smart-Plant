// Store products.
//
//   GET    /products                 everyone: approved products
//   GET    /products?all=1           admin: every product; company: approved + its own
//   POST   /products                 admin or company: add one
//   PATCH  /products/:id             admin: any product; company: its own
//   DELETE /products/:id             admin: any product; company: its own
//   POST   /products/uploads         admin or company: product photo -> { path }
//   PUT    /products/:id/variants    admin or company (its own): the sizes, each
//                                    [{ id?, label, price, stock }]; [] removes them
//
// A company's new product waits for an admin (approved = false). Only an
// admin can approve, and a company can't move a product to another company.

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const express = require('express');
const multer = require('multer');
const db = require('../db');
const { requireAuth, requireRole, optionalAuth } = require('./auth');
const { SALE_JOIN, SALE_PRICE } = require('./product_offers');

const router = express.Router();

const UPLOAD_DIR = path.join(__dirname, '..', 'uploads');
fs.mkdirSync(UPLOAD_DIR, { recursive: true });

const CATEGORIES = new Set([
  'indoor', 'lowLight', 'petFriendly', 'airPurifying', 'succulents', 'outdoor', 'ceramics',
  'treatments', 'rare', 'trees', 'seeds', 'tools', 'fertilizers',
]);
const TREATS = new Set(['fungus', 'pests', 'bacteria', 'rot', 'nutrients', 'water', 'sun']);
const LIGHTS = new Set(['low', 'medium', 'indirect', 'bright']);
const DIFFICULTIES = new Set(['easy', 'moderate', 'expert']);
const IMAGE_TYPES = { 'image/jpeg': '.jpg', 'image/png': '.png', 'image/webp': '.webp' };

function fail(res, status, code, detail) {
  return res.status(status).json({ code, detail });
}

const SELECT = `
  SELECT p.id, p.name, p.name_ar, c.name AS company, c.id AS company_id, c.logo_url AS company_logo,
         p.description_en, p.description_ar, p.image_asset, p.model_asset,
         (${SALE_PRICE})::float AS price,
         (CASE WHEN so.percent IS NULL THEN p.old_price ELSE p.price END)::float AS old_price,
         p.price::float AS base_price, so.percent AS sale_percent, so.ends_at AS sale_ends,
         p.badge_label, p.stock, p.approved,
         p.light, p.water_every_days, p.difficulty, p.pet_safe, p.treats,
         COALESCE(array_agg(DISTINCT pc.category)
                  FILTER (WHERE pc.category IS NOT NULL), '{}') AS categories,
         COALESCE(round(avg(r.stars), 1), 0)::float AS rating,
         count(DISTINCT r.id)::int AS review_count,
         (SELECT COALESCE(json_agg(json_build_object(
                   'id', v.id::text, 'label', v.label, 'stock', v.stock,
                   'basePrice', v.price::float,
                   'price', (CASE WHEN so.percent IS NULL THEN v.price
                             ELSE round(v.price * (100 - so.percent) / 100, 2) END)::float)
                   ORDER BY v.sort, v.id), '[]')
          FROM product_variants v WHERE v.product_id = p.id AND NOT v.archived) AS variants
  FROM products p
  JOIN companies c ON c.id = p.company_id${SALE_JOIN}
  LEFT JOIN product_categories pc ON pc.product_id = p.id
  LEFT JOIN product_reviews r ON r.product_id = p.id`;
const GROUP = ' GROUP BY p.id, c.name, c.id, c.logo_url, so.percent, so.ends_at';

const one = async (id) =>
  (await db.query(`${SELECT} WHERE p.id = $1 ${GROUP}`, [id])).rows[0];

/** The company that belongs to the signed-in company account. */
const myCompany = async (userId) =>
  (await db.query('SELECT * FROM companies WHERE user_id = $1', [userId])).rows[0];

/** Checks the body; returns [fields, errorCode]. `partial` for PATCH. */
function readBody(b, partial) {
  const f = {};
  const has = (k) => b[k] !== undefined;
  if (!partial || has('name')) {
    f.name = typeof b.name === 'string' ? b.name.trim() : '';
    if (f.name.length < 2) return [null, 'bad_name'];
  }
  if (!partial || has('price')) {
    f.price = Number(b.price);
    if (!Number.isFinite(f.price) || f.price < 0) return [null, 'bad_price'];
  }
  if (!partial || has('stock')) {
    f.stock = Number(b.stock ?? 20);
    if (!Number.isInteger(f.stock) || f.stock < 0) return [null, 'bad_stock'];
  }
  for (const k of ['descriptionEn', 'descriptionAr', 'badgeLabel', 'imageAsset']) {
    if (has(k)) f[k] = typeof b[k] === 'string' ? b[k].trim() : '';
  }
  if (has('treats')) {
    if (!Array.isArray(b.treats) || !b.treats.every((t) => TREATS.has(t))) {
      return [null, 'bad_treats'];
    }
    f.treats = [...new Set(b.treats)];
  }
  if (has('categories')) {
    if (!Array.isArray(b.categories) || !b.categories.every((c) => CATEGORIES.has(c))) {
      return [null, 'bad_category'];
    }
    f.categories = [...new Set(b.categories)];
  }
  if (has('light') && b.light !== null && !LIGHTS.has(b.light)) return [null, 'bad_light'];
  if (has('waterEveryDays') && b.waterEveryDays !== null &&
      !(Number.isInteger(b.waterEveryDays) && b.waterEveryDays >= 1 && b.waterEveryDays <= 60)) {
    return [null, 'bad_water'];
  }
  if (has('petSafe') && b.petSafe !== null && typeof b.petSafe !== 'boolean') return [null, 'bad_input'];
  if (has('difficulty') && b.difficulty !== null && !DIFFICULTIES.has(b.difficulty)) {
    return [null, 'bad_difficulty'];
  }
  for (const k of ['light', 'difficulty', 'waterEveryDays', 'petSafe', 'company', 'approved']) {
    if (has(k)) f[k] = b[k];
  }
  return [f, null];
}

/** "Olive Tree" -> "olive-tree-3f9a" (the suffix keeps ids unique). */
function newId(name) {
  const slug = name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 40);
  return `${slug || 'product'}-${crypto.randomBytes(2).toString('hex')}`;
}

async function setCategories(client, id, categories) {
  await client.query('DELETE FROM product_categories WHERE product_id = $1', [id]);
  for (const c of categories) {
    await client.query('INSERT INTO product_categories (product_id, category) VALUES ($1, $2)', [id, c]);
  }
}

// ───────────────────────── Read ─────────────────────────

router.get('/', optionalAuth, async (req, res) => {
  try {
    const role = req.auth?.role;
    // Archived products never show; they only stay for old bills.
    let where = 'WHERE p.approved AND NOT p.archived';
    const params = [];
    if (req.query.all && role === 'admin') {
      where = 'WHERE NOT p.archived';
    } else if (req.query.all && role === 'vendor') {
      where = 'WHERE NOT p.archived AND (p.approved OR c.user_id = $1)';
      params.push(req.auth.userId);
    }
    const { rows } = await db.query(`${SELECT} ${where} ${GROUP} ORDER BY p.created_at, p.id`, params);
    return res.json(rows);
  } catch (error) {
    console.error('Loading products failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not load products.');
  }
});

// GET /products/best-sellers: products on sale, most pieces sold first
// (orders that weren't cancelled). [{ id, sold }]
router.get('/best-sellers', async (_req, res) => {
  try {
    const { rows } = await db.query(
      `SELECT i.product_id AS id, sum(i.quantity)::int AS sold
       FROM order_items i
       JOIN orders o ON o.id = i.order_id AND o.status <> 'cancelled'
       JOIN products p ON p.id = i.product_id AND p.approved AND NOT p.archived
       GROUP BY i.product_id
       ORDER BY sold DESC, i.product_id
       LIMIT 20`);
    return res.json(rows);
  } catch (error) {
    console.error('Best sellers failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not load best sellers.');
  }
});

router.get('/:id', async (req, res) => {
  try {
    const p = await one(req.params.id);
    if (!p || !p.approved) return fail(res, 404, 'not_found', 'Product not found.');
    return res.json(p);
  } catch (error) {
    console.error('Loading product failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not load the product.');
  }
});

// ───────────────────────── Write ─────────────────────────

const staff = [requireAuth, requireRole('admin', 'vendor')];

router.post('/', ...staff, async (req, res) => {
  const [f, err] = readBody(req.body || {}, false);
  if (err) return fail(res, 400, err, 'Check the product details.');

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');
    let companyId;
    let approved;
    if (req.auth.role === 'vendor') {
      // A company always adds to itself, and waits for the admin.
      const c = await myCompany(req.auth.userId);
      if (!c) throw Object.assign(new Error('no company'), { status: 403, code: 'forbidden' });
      companyId = c.id;
      approved = false;
    } else {
      // The admin names the company; a new name makes a new supplier.
      const name = typeof f.company === 'string' ? f.company.trim() : '';
      if (!name) throw Object.assign(new Error('company'), { status: 400, code: 'bad_company' });
      const c = await client.query(
        `INSERT INTO companies (name, approved) VALUES ($1, true)
         ON CONFLICT (name) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
        [name],
      );
      companyId = c.rows[0].id;
      approved = f.approved !== false;
    }

    const id = newId(f.name);
    await client.query(
      `INSERT INTO products (id, company_id, name, description_en, description_ar, image_asset,
                             price, stock, badge_label, approved, light, water_every_days,
                             difficulty, pet_safe, treats)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)`,
      [
        id, companyId, f.name, f.descriptionEn || '', f.descriptionAr || '',
        f.imageAsset || 'assets/images/store_nordic_pot.jpg', f.price, f.stock,
        f.badgeLabel || 'New', approved, f.light ?? null, f.waterEveryDays ?? null,
        f.difficulty ?? null, f.petSafe ?? null, f.treats || [],
      ],
    );
    await setCategories(client, id, f.categories || []);
    await client.query('COMMIT');
    return res.status(201).json(await one(id));
  } catch (error) {
    await client.query('ROLLBACK');
    if (error.status) return fail(res, error.status, error.code, 'Not allowed.');
    console.error('Adding product failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not save the product.');
  } finally {
    client.release();
  }
});

/** Loads the product and checks the caller may change it. */
async function editable(req, res) {
  const p = await one(req.params.id);
  if (!p) {
    fail(res, 404, 'not_found', 'Product not found.');
    return null;
  }
  if (req.auth.role === 'vendor') {
    const c = await myCompany(req.auth.userId);
    if (!c || Number(c.id) !== Number(p.company_id)) {
      fail(res, 403, 'forbidden', 'This product belongs to another company.');
      return null;
    }
  }
  return p;
}

router.patch('/:id', ...staff, async (req, res) => {
  const [f, err] = readBody(req.body || {}, true);
  if (err) return fail(res, 400, err, 'Check the product details.');
  const client = await db.pool.connect();
  try {
    const p = await editable(req, res);
    if (!p) return undefined;

    const cols = {
      name: f.name,
      price: f.price,
      stock: f.stock,
      description_en: f.descriptionEn,
      description_ar: f.descriptionAr,
      badge_label: f.badgeLabel,
      image_asset: f.imageAsset,
      light: f.light,
      water_every_days: f.waterEveryDays,
      difficulty: f.difficulty,
      pet_safe: f.petSafe,
      treats: f.treats,
    };
    // Only the admin approves; a company editing its product sends it back
    // for review only if the admin had not approved it yet (no change here).
    if (req.auth.role === 'admin' && typeof f.approved === 'boolean') cols.approved = f.approved;

    await client.query('BEGIN');
    if (req.auth.role === 'admin' && typeof f.company === 'string' && f.company.trim()) {
      const c = await client.query(
        `INSERT INTO companies (name, approved) VALUES ($1, true)
         ON CONFLICT (name) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
        [f.company.trim()],
      );
      cols.company_id = c.rows[0].id;
    }
    const entries = Object.entries(cols).filter(([, v]) => v !== undefined);
    if (entries.length) {
      const sets = entries.map(([k], i) => `${k} = $${i + 2}`).join(', ');
      await client.query(`UPDATE products SET ${sets} WHERE id = $1`, [
        p.id,
        ...entries.map(([, v]) => v),
      ]);
    }
    if (f.categories) await setCategories(client, p.id, f.categories);
    await client.query('COMMIT');
    return res.json(await one(p.id));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    console.error('Updating product failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not save the product.');
  } finally {
    client.release();
  }
});

router.delete('/:id', ...staff, async (req, res) => {
  try {
    const p = await editable(req, res);
    if (!p) return undefined;
    await db.query('DELETE FROM products WHERE id = $1', [p.id]);
    return res.json({ ok: true });
  } catch (error) {
    // Products that were ordered stay, so old bills keep their lines.
    if (error.code === '23503') {
      return fail(res, 409, 'in_orders', 'This product is in past orders; set its stock to 0 instead.');
    }
    console.error('Deleting product failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not delete the product.');
  }
});

// ───────────────────────── Photos ─────────────────────────

const photo = multer({
  storage: multer.diskStorage({
    destination: UPLOAD_DIR,
    filename: (_req, file, cb) =>
      cb(null, `${Date.now()}-${crypto.randomBytes(6).toString('hex')}${IMAGE_TYPES[file.mimetype] || ''}`),
  }),
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => cb(null, Boolean(IMAGE_TYPES[file.mimetype])),
});

/** Saves one photo (field "image") and answers { path: '/uploads/...' }. */
function photoUpload(req, res) {
  photo.single('image')(req, res, (error) => {
    if (error?.code === 'LIMIT_FILE_SIZE') return fail(res, 413, 'too_big', 'Photo must be under 5 MB.');
    if (error || !req.file) return fail(res, 400, 'bad_image', 'Send a JPG, PNG or WEBP photo.');
    return res.status(201).json({ path: `/uploads/${req.file.filename}` });
  });
}

router.post('/uploads', ...staff, photoUpload);

// The sizes (or weights) of a product. Sizes left out are archived, so old
// bills keep them. With sizes, the product's price is the cheapest size
// and its stock is all the sizes together.
router.put('/:id/variants', ...staff, async (req, res) => {
  const list = Array.isArray(req.body) ? req.body : req.body?.variants;
  if (!Array.isArray(list) || list.length > 12) return fail(res, 400, 'bad_variants', 'Check the sizes.');
  const clean = [];
  for (const v of list) {
    const label = typeof v?.label === 'string' ? v.label.trim().slice(0, 40) : '';
    const price = Number(v?.price);
    const stock = Number(v?.stock);
    if (!label || !Number.isFinite(price) || price < 0 || !Number.isInteger(stock) || stock < 0) {
      return fail(res, 400, 'bad_variants', 'Each size needs a name, a price and a stock.');
    }
    clean.push({ id: Number(v.id) || null, label, price, stock });
  }
  const client = await db.pool.connect();
  try {
    const p = await editable(req, res);
    if (!p) return undefined;
    await client.query('BEGIN');
    const keep = [];
    for (const [i, v] of clean.entries()) {
      let id = null;
      if (v.id) {
        const { rows } = await client.query(
          `UPDATE product_variants SET label = $3, price = $4, stock = $5, sort = $6, archived = false
           WHERE id = $1 AND product_id = $2 RETURNING id`, [v.id, p.id, v.label, v.price, v.stock, i]);
        id = rows[0]?.id;
      }
      if (!id) {
        const { rows } = await client.query(
          `INSERT INTO product_variants (product_id, label, price, stock, sort)
           VALUES ($1, $2, $3, $4, $5) RETURNING id`, [p.id, v.label, v.price, v.stock, i]);
        id = rows[0].id;
      }
      keep.push(id);
    }
    await client.query(
      `UPDATE product_variants SET archived = true
       WHERE product_id = $1 AND NOT (id = ANY($2::bigint[]))`, [p.id, keep]);
    // Carts holding a removed size lose that line.
    await client.query(
      `DELETE FROM cart_items WHERE product_id = $1 AND variant_id IS NOT NULL
         AND NOT (variant_id = ANY($2::bigint[]))`, [p.id, keep]);
    if (clean.length) {
      await client.query('UPDATE products SET price = $2, stock = $3 WHERE id = $1', [
        p.id, Math.min(...clean.map((v) => v.price)), clean.reduce((n, v) => n + v.stock, 0)]);
    }
    await client.query('COMMIT');
    return res.json(await one(p.id));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    console.error('Saving sizes failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not save the sizes.');
  } finally {
    client.release();
  }
});

module.exports = { router, UPLOAD_DIR, photoUpload };
