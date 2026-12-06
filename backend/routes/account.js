// The signed-in user's own things.
//
//   PATCH  /me                      { name, phone, city }
//   GET    /me/prefs                { settings, readNotifications }
//   PUT    /me/prefs                { settings?, readNotifications? }
//   GET    /addresses               my addresses
//   POST   /addresses               { label, city, street, phone, lat?, lng?, isDefault? }
//   PATCH  /addresses/:id           same fields as POST (edit, move the pin)
//   PATCH  /addresses/:id/default
//   DELETE /addresses/:id
//   GET    /favorites               product ids
//   PUT    /favorites/:productId
//   DELETE /favorites/:productId
//   GET    /cart                    { productId: quantity }
//   PUT    /cart                    { productId: quantity } replaces the cart
//   GET    /coupons                 everyone: offers running today. They apply
//                                   on their own at checkout, nothing to type.
//                                   (?all=1 for the admin: upcoming and ended
//                                   too, with how many orders used each)
//   POST   /coupons                 admin: { titleEn, titleAr, percent | amount,
//                                   minSubtotal, starts, expires, firstOrderOnly }
//   PATCH  /coupons/:code           admin: same fields
//   DELETE /coupons/:code           admin: removed, or ended today when orders used it

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole, optionalAuth } = require('./auth');
const { Refuse, handle, transaction, str, num } = require('./util');

const router = express.Router();

// ───────────────────────── Profile ─────────────────────────

router.patch('/me', requireAuth, handle('Saving profile', async (req, res) => {
  const name = str(req.body?.name);
  if (name.length < 2) throw new Refuse(400, 'bad_name', 'Enter your full name.');
  const { rows: [u] } = await db.query(
    `UPDATE users SET full_name = $1, phone = $2, city = $3 WHERE id = $4
     RETURNING id, role, full_name, full_name_ar, email, phone, city`,
    [name, str(req.body?.phone) || null, str(req.body?.city) || null, req.auth.userId]);
  res.json({
    id: Number(u.id), role: u.role, name: u.full_name, nameAr: u.full_name_ar,
    email: u.email, phone: u.phone, city: u.city,
  });
}));

router.get('/me/prefs', requireAuth, handle('Loading settings', async (req, res) => {
  const { rows: [u] } = await db.query(
    'SELECT settings, read_notifications FROM users WHERE id = $1', [req.auth.userId]);
  res.json({ settings: u.settings, readNotifications: u.read_notifications });
}));

router.put('/me/prefs', requireAuth, handle('Saving settings', async (req, res) => {
  const b = req.body || {};
  if (b.settings !== undefined && (typeof b.settings !== 'object' || Array.isArray(b.settings))) {
    throw new Refuse(400, 'bad_settings');
  }
  const read = Array.isArray(b.readNotifications)
    ? b.readNotifications.filter((k) => typeof k === 'string').slice(-500)
    : undefined;
  const { rows: [u] } = await db.query(
    `UPDATE users SET settings = COALESCE($1, settings),
                      read_notifications = COALESCE($2, read_notifications)
     WHERE id = $3 RETURNING settings, read_notifications`,
    [b.settings === undefined ? null : JSON.stringify(b.settings), read ?? null, req.auth.userId]);
  res.json({ settings: u.settings, readNotifications: u.read_notifications });
}));

// ───────────────────────── Addresses ─────────────────────────

const address = (a) => ({
  id: String(a.id), label: a.label, city: a.city, street: a.street, phone: a.phone,
  lat: a.lat, lng: a.lng, isDefault: a.is_default,
});

async function myAddresses(userId) {
  const { rows } = await db.query(
    'SELECT * FROM addresses WHERE user_id = $1 ORDER BY is_default DESC, id', [userId]);
  return rows.map(address);
}

router.get('/addresses', requireAuth, handle('Loading addresses', async (req, res) => {
  res.json(await myAddresses(req.auth.userId));
}));

router.post('/addresses', requireAuth, handle('Adding address', async (req, res) => {
  const b = req.body || {};
  const f = { label: str(b.label), city: str(b.city), street: str(b.street), phone: str(b.phone) };
  if (Object.values(f).some((v) => !v)) throw new Refuse(400, 'bad_address', 'Fill in every field.');
  await transaction(async (c) => {
    const { rowCount } = await c.query('SELECT 1 FROM addresses WHERE user_id = $1', [req.auth.userId]);
    const makeDefault = b.isDefault === true || rowCount === 0;
    if (makeDefault) await c.query('UPDATE addresses SET is_default = false WHERE user_id = $1', [req.auth.userId]);
    await c.query(
      `INSERT INTO addresses (user_id, label, city, street, phone, lat, lng, is_default)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [req.auth.userId, f.label, f.city, f.street, f.phone, num(b.lat), num(b.lng), makeDefault]);
  });
  res.status(201).json(await myAddresses(req.auth.userId));
}));

// Edit an address: its name, city, street, phone and map pin (lat/lng
// null clears the pin).
router.patch('/addresses/:id', requireAuth, handle('Editing address', async (req, res) => {
  if (!Number.isInteger(Number(req.params.id))) throw new Refuse(404, 'not_found');
  const b = req.body || {};
  const f = { label: str(b.label), city: str(b.city), street: str(b.street), phone: str(b.phone) };
  if (Object.values(f).some((v) => !v)) throw new Refuse(400, 'bad_address', 'Fill in every field.');
  const { rowCount } = await db.query(
    `UPDATE addresses SET label = $1, city = $2, street = $3, phone = $4, lat = $5, lng = $6
     WHERE id = $7 AND user_id = $8`,
    [f.label, f.city, f.street, f.phone, num(b.lat), num(b.lng), Number(req.params.id), req.auth.userId]);
  if (rowCount === 0) throw new Refuse(404, 'not_found');
  res.json(await myAddresses(req.auth.userId));
}));

router.patch('/addresses/:id/default', requireAuth, handle('Default address', async (req, res) => {
  if (!Number.isInteger(Number(req.params.id))) throw new Refuse(404, 'not_found');
  await transaction(async (c) => {
    const { rowCount } = await c.query(
      'SELECT 1 FROM addresses WHERE id = $1 AND user_id = $2', [Number(req.params.id), req.auth.userId]);
    if (rowCount === 0) throw new Refuse(404, 'not_found');
    await c.query('UPDATE addresses SET is_default = false WHERE user_id = $1', [req.auth.userId]);
    await c.query('UPDATE addresses SET is_default = true WHERE id = $1', [Number(req.params.id)]);
  });
  res.json(await myAddresses(req.auth.userId));
}));

router.delete('/addresses/:id', requireAuth, handle('Removing address', async (req, res) => {
  if (!Number.isInteger(Number(req.params.id))) throw new Refuse(404, 'not_found');
  await transaction(async (c) => {
    const { rows } = await c.query(
      'DELETE FROM addresses WHERE id = $1 AND user_id = $2 RETURNING is_default',
      [Number(req.params.id), req.auth.userId]);
    if (!rows[0]) throw new Refuse(404, 'not_found');
    // Removing the default makes the oldest one left the default.
    if (rows[0].is_default) {
      await c.query(
        `UPDATE addresses SET is_default = true WHERE id = (
           SELECT id FROM addresses WHERE user_id = $1 ORDER BY id LIMIT 1)`, [req.auth.userId]);
    }
  });
  res.json(await myAddresses(req.auth.userId));
}));

// ───────────────────────── Favorites and cart ─────────────────────────

const favorites = async (userId) =>
  (await db.query('SELECT product_id FROM favorites WHERE user_id = $1', [userId]))
    .rows.map((r) => r.product_id);

router.get('/favorites', requireAuth, handle('Loading favorites', async (req, res) => {
  res.json(await favorites(req.auth.userId));
}));

router.put('/favorites/:productId', requireAuth, handle('Adding favorite', async (req, res) => {
  await db.query(
    'INSERT INTO favorites (user_id, product_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
    [req.auth.userId, req.params.productId]);
  res.json(await favorites(req.auth.userId));
}));

router.delete('/favorites/:productId', requireAuth, handle('Removing favorite', async (req, res) => {
  await db.query('DELETE FROM favorites WHERE user_id = $1 AND product_id = $2',
    [req.auth.userId, req.params.productId]);
  res.json(await favorites(req.auth.userId));
}));

// Cart keys are the product id, or "productId::variantId" for a size.
const cart = async (userId) => Object.fromEntries(
  (await db.query('SELECT product_id, variant_id, quantity FROM cart_items WHERE user_id = $1', [userId]))
    .rows.map((r) => [r.variant_id ? `${r.product_id}::${r.variant_id}` : r.product_id, r.quantity]));

router.get('/cart', requireAuth, handle('Loading cart', async (req, res) => {
  res.json(await cart(req.auth.userId));
}));

router.put('/cart', requireAuth, handle('Saving cart', async (req, res) => {
  const lines = Object.entries(req.body || {})
    .filter(([id, q]) => typeof id === 'string' && Number.isInteger(q) && q > 0 && q < 100);
  await transaction(async (c) => {
    await c.query('DELETE FROM cart_items WHERE user_id = $1', [req.auth.userId]);
    for (const [key, q] of lines) {
      const [id, v] = key.split('::');
      // Products (or sizes) that no longer exist are skipped, not an error.
      if (v) {
        await c.query(
          `INSERT INTO cart_items (user_id, product_id, variant_id, quantity)
           SELECT $1, product_id, id, $3 FROM product_variants
           WHERE id = $2 AND product_id = $4 AND NOT archived`,
          [req.auth.userId, Number(v) || 0, q, id]);
      } else {
        await c.query(
          `INSERT INTO cart_items (user_id, product_id, quantity)
           SELECT $1, id, $3 FROM products WHERE id = $2`, [req.auth.userId, id, q]);
      }
    }
  });
  res.json(await cart(req.auth.userId));
}));

// ───────────────────────── Coupons ─────────────────────────

const couponJson = (c) => ({
  code: c.code, titleEn: c.title_en, titleAr: c.title_ar, percent: c.percent,
  amount: c.amount, minSubtotal: c.min_subtotal, starts: c.starts_at,
  expires: c.expires_at, firstOrderOnly: c.first_order_only,
  ...(c.used === undefined ? {} : { used: c.used }),
});

const COUPON_COLUMNS = `c.code, c.title_en, c.title_ar, c.percent, c.amount::float,
  c.min_subtotal::float, to_char(c.starts_at, 'YYYY-MM-DD') AS starts_at,
  to_char(c.expires_at, 'YYYY-MM-DD') AS expires_at, c.first_order_only`;

router.get('/coupons', optionalAuth, handle('Loading coupons', async (req, res) => {
  const all = req.query.all === '1' && req.auth?.role === 'admin';
  const { rows } = all
    ? await db.query(
      `SELECT ${COUPON_COLUMNS},
              (SELECT count(*)::int FROM orders o WHERE o.coupon_code = c.code) AS used
       FROM coupons c ORDER BY c.expires_at DESC, c.starts_at DESC`)
    : await db.query(
      `SELECT ${COUPON_COLUMNS} FROM coupons c
       WHERE c.starts_at <= current_date AND c.expires_at >= current_date
       ORDER BY c.min_subtotal, c.expires_at`);
  res.json(rows.map(couponJson));
}));

/** Checks an offer from the admin form. */
function readCoupon(b) {
  const titleEn = str(b?.titleEn);
  const titleAr = str(b?.titleAr);
  const percent = num(b?.percent);
  const amount = num(b?.amount);
  const minSubtotal = num(b?.minSubtotal) ?? 0;
  const expires = str(b?.expires);
  const starts = str(b?.starts) || new Date().toISOString().slice(0, 10);
  if (!titleAr && !titleEn) throw new Refuse(400, 'need_title', 'Write what the offer is.');
  if ((percent === null) === (amount === null)) {
    throw new Refuse(400, 'bad_discount', 'Choose a percentage or an amount.');
  }
  if (percent !== null && !(Number.isInteger(percent) && percent >= 1 && percent <= 90)) {
    throw new Refuse(400, 'bad_percent', 'The percentage is 1 to 90.');
  }
  if (amount !== null && !(amount > 0 && amount <= 1000)) {
    throw new Refuse(400, 'bad_amount', 'The amount is more than 0.');
  }
  if (!(minSubtotal >= 0)) throw new Refuse(400, 'bad_min', 'Check the minimum order.');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(expires) || Number.isNaN(Date.parse(expires))) {
    throw new Refuse(400, 'bad_date', 'Choose the last day of the offer.');
  }
  if (!/^\d{4}-\d{2}-\d{2}$/.test(starts) || Number.isNaN(Date.parse(starts))) {
    throw new Refuse(400, 'bad_start', 'Choose the first day of the offer.');
  }
  if (starts > expires) throw new Refuse(400, 'bad_range', 'The offer ends before it starts.');
  return {
    titleEn: titleEn || titleAr, titleAr: titleAr || titleEn,
    percent, amount, minSubtotal, starts, expires,
    firstOrderOnly: b?.firstOrderOnly === true,
  };
}

async function oneCoupon(code) {
  const { rows } = await db.query(
    `SELECT ${COUPON_COLUMNS},
            (SELECT count(*)::int FROM orders o WHERE o.coupon_code = c.code) AS used
     FROM coupons c WHERE c.code = $1`, [code]);
  if (!rows[0]) throw new Refuse(404, 'not_found', 'Offer not found.');
  return couponJson(rows[0]);
}

router.post('/coupons', requireAuth, requireRole('admin'), handle('Adding offer', async (req, res) => {
  // Offers apply on their own, so the code is only an internal name.
  const code = str(req.body?.code).toUpperCase() ||
    `OFFER${Date.now().toString(36).toUpperCase()}`;
  if (!/^[A-Z0-9]{3,20}$/.test(code)) {
    throw new Refuse(400, 'bad_code', 'The code is 3 to 20 English letters or numbers.');
  }
  const c = readCoupon(req.body);
  try {
    await db.query(
      `INSERT INTO coupons (code, title_en, title_ar, percent, amount, min_subtotal,
                            starts_at, expires_at, first_order_only)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
      [code, c.titleEn, c.titleAr, c.percent, c.amount, c.minSubtotal,
        c.starts, c.expires, c.firstOrderOnly]);
  } catch (e) {
    if (e.code === '23505') throw new Refuse(409, 'code_taken', 'This code already exists.');
    throw e;
  }
  res.status(201).json(await oneCoupon(code));
}));

router.patch('/coupons/:code', requireAuth, requireRole('admin'), handle('Editing offer', async (req, res) => {
  const code = str(req.params.code).toUpperCase();
  const c = readCoupon(req.body);
  const { rowCount } = await db.query(
    `UPDATE coupons SET title_en = $2, title_ar = $3, percent = $4, amount = $5,
            min_subtotal = $6, starts_at = $7, expires_at = $8, first_order_only = $9
     WHERE code = $1`,
    [code, c.titleEn, c.titleAr, c.percent, c.amount, c.minSubtotal,
      c.starts, c.expires, c.firstOrderOnly]);
  if (rowCount === 0) throw new Refuse(404, 'not_found', 'Offer not found.');
  res.json(await oneCoupon(code));
}));

router.delete('/coupons/:code', requireAuth, requireRole('admin'), handle('Removing offer', async (req, res) => {
  const code = str(req.params.code).toUpperCase();
  const { rows: [u] } = await db.query(
    'SELECT count(*)::int AS n FROM orders WHERE coupon_code = $1', [code]);
  if (u.n > 0) {
    // Old orders point at it: end it instead, so their receipts stay right.
    await db.query(
      `UPDATE coupons SET expires_at = current_date - 1,
              starts_at = LEAST(starts_at, current_date - 1) WHERE code = $1`, [code]);
    return res.json({ ok: true, ended: true });
  }
  const { rowCount } = await db.query('DELETE FROM coupons WHERE code = $1', [code]);
  if (rowCount === 0) throw new Refuse(404, 'not_found', 'Offer not found.');
  res.json({ ok: true, ended: false });
}));

module.exports = { router };
