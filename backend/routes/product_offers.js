// Price offers a company asks for on its own products. The admin approves
// (or turns down) each one; an approved offer lowers the product's price
// in the store on its days, with the old price shown crossed out.
//
//   GET    /product-offers/mine   company: its offers, newest first
//   POST   /product-offers        company: { productId, percent, startsAt, endsAt, note? }
//   DELETE /product-offers/:id    company: withdraw a waiting one, or end a running one today
//   GET    /product-offers        admin: all (?pending=1 for waiting only)
//   PATCH  /product-offers/:id    admin: { status: 'approved' | 'rejected', adminNote? }

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { Refuse, handle, str } = require('./util');

const router = express.Router();

/**
 * The offer running today on product `p` (as `so`), for joins: the best
 * approved one whose days include today.
 */
const SALE_JOIN = `
  LEFT JOIN LATERAL (
    SELECT po.percent, po.ends_at FROM product_offers po
    WHERE po.product_id = p.id AND po.status = 'approved'
      AND current_date BETWEEN po.starts_at AND po.ends_at
    ORDER BY po.percent DESC LIMIT 1
  ) so ON true`;

/** The price customers pay today, as SQL over `p` and `so`. */
const SALE_PRICE = 'CASE WHEN so.percent IS NULL THEN p.price ELSE round(p.price * (100 - so.percent) / 100, 2) END';

const MAX_DAYS = 60;

const SELECT = `
  SELECT o.*, p.name AS product_name, p.name_ar AS product_name_ar,
         p.image_asset, p.price::float AS price, c.name AS company_name
  FROM product_offers o
  JOIN products p ON p.id = o.product_id
  JOIN companies c ON c.id = o.company_id`;

const day = (d) => (d instanceof Date
  ? `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
  : d);

const toJson = (o) => ({
  id: String(o.id),
  productId: o.product_id,
  productName: o.product_name_ar || o.product_name,
  productNameEn: o.product_name,
  imageAsset: o.image_asset,
  price: o.price,
  salePrice: Math.round(o.price * (100 - o.percent)) / 100,
  percent: o.percent,
  startsAt: day(o.starts_at),
  endsAt: day(o.ends_at),
  note: o.note,
  status: o.status,
  adminNote: o.admin_note,
  createdAt: o.created_at,
  company: { id: String(o.company_id), name: o.company_name },
});

async function one(id) {
  const { rows: [o] } = await db.query(`${SELECT} WHERE o.id = $1`, [Number(id)]);
  if (!o) throw new Refuse(404, 'not_found', 'Offer not found.');
  return o;
}

async function myCompanyId(userId) {
  const { rows: [c] } = await db.query(
    'SELECT id, approved FROM companies WHERE user_id = $1', [userId]);
  if (!c) throw new Refuse(403, 'forbidden', 'No company for this account.');
  if (!c.approved) throw new Refuse(403, 'company_pending', 'The company is not approved yet.');
  return c.id;
}

const isDay = (s) => /^\d{4}-\d{2}-\d{2}$/.test(s) && !Number.isNaN(Date.parse(s));

router.get('/product-offers/mine', requireAuth, requireRole('vendor'),
  handle('Loading offers', async (req, res) => {
    const companyId = await myCompanyId(req.auth.userId);
    const { rows } = await db.query(
      `${SELECT} WHERE o.company_id = $1 ORDER BY o.created_at DESC LIMIT 200`, [companyId]);
    res.json(rows.map(toJson));
  }));

router.post('/product-offers', requireAuth, requireRole('vendor'),
  handle('Adding offer', async (req, res) => {
    const companyId = await myCompanyId(req.auth.userId);
    const b = req.body || {};
    const productId = str(b.productId);
    const percent = Number(b.percent);
    const startsAt = str(b.startsAt);
    const endsAt = str(b.endsAt);
    const note = str(b.note).slice(0, 300);

    if (!Number.isInteger(percent) || percent < 5 || percent > 70) {
      throw new Refuse(400, 'bad_percent', 'The discount is between 5% and 70%.');
    }
    if (!isDay(startsAt) || !isDay(endsAt)) throw new Refuse(400, 'bad_dates', 'Pick the days.');
    const { rows: [d] } = await db.query(
      `SELECT $1::date >= current_date AS future, $2::date >= $1::date AS ordered,
              ($2::date - $1::date) AS days`, [startsAt, endsAt]);
    if (!d.future) throw new Refuse(400, 'bad_dates', 'The offer can\'t start in the past.');
    if (!d.ordered) throw new Refuse(400, 'bad_dates', 'The end is before the start.');
    if (d.days > MAX_DAYS) throw new Refuse(400, 'too_long', `At most ${MAX_DAYS} days.`);

    const { rows: [p] } = await db.query(
      'SELECT id, approved, archived FROM products WHERE id = $1 AND company_id = $2',
      [productId, companyId]);
    if (!p) throw new Refuse(404, 'not_found', 'Not one of your products.');
    if (!p.approved || p.archived) {
      throw new Refuse(409, 'not_live', 'The product must be live in the store first.');
    }
    const { rowCount: clash } = await db.query(
      `SELECT 1 FROM product_offers
       WHERE product_id = $1 AND status IN ('pending', 'approved')
         AND starts_at <= $3::date AND ends_at >= $2::date`,
      [productId, startsAt, endsAt]);
    if (clash) {
      throw new Refuse(409, 'overlap', 'This product already has an offer on these days.');
    }

    const { rows: [o] } = await db.query(
      `INSERT INTO product_offers (company_id, product_id, percent, starts_at, ends_at, note)
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING id`,
      [companyId, productId, percent, startsAt, endsAt, note]);
    res.status(201).json(toJson(await one(o.id)));
  }));

router.delete('/product-offers/:id', requireAuth, requireRole('vendor', 'admin'),
  handle('Removing offer', async (req, res) => {
    const o = await one(req.params.id);
    if (req.auth.role === 'vendor') {
      const companyId = await myCompanyId(req.auth.userId);
      if (String(o.company_id) !== String(companyId)) throw new Refuse(404, 'not_found');
    }
    // An approved offer that already ran on earlier days is kept as history
    // and just ends yesterday. Orders keep the price they were bought at.
    const { rows: [t] } = await db.query(
      'SELECT $1::date < current_date AS ran_before', [day(o.starts_at)]);
    if (o.status === 'approved' && t.ran_before) {
      await db.query(
        `UPDATE product_offers SET ends_at = LEAST(ends_at, current_date - 1) WHERE id = $1`,
        [o.id]);
      return res.json(toJson(await one(o.id)));
    }
    await db.query('DELETE FROM product_offers WHERE id = $1', [o.id]);
    res.json({ ok: true, removed: true });
  }));

router.get('/product-offers', requireAuth, requireRole('admin'),
  handle('Loading offers', async (req, res) => {
    const { rows } = await db.query(
      `${SELECT} ${req.query.pending === '1' ? "WHERE o.status = 'pending'" : ''}
       ORDER BY (o.status = 'pending') DESC, o.created_at DESC LIMIT 300`);
    res.json(rows.map(toJson));
  }));

router.patch('/product-offers/:id', requireAuth, requireRole('admin'),
  handle('Deciding offer', async (req, res) => {
    const status = str(req.body?.status);
    if (!['approved', 'rejected'].includes(status)) throw new Refuse(400, 'bad_status');
    const adminNote = str(req.body?.adminNote).slice(0, 300) || null;
    const o = await one(req.params.id);
    if (status === 'approved') {
      const { rowCount: clash } = await db.query(
        `SELECT 1 FROM product_offers
         WHERE product_id = $1 AND id <> $2 AND status = 'approved'
           AND starts_at <= $4 AND ends_at >= $3`,
        [o.product_id, o.id, o.starts_at, o.ends_at]);
      if (clash) throw new Refuse(409, 'overlap', 'Another approved offer covers these days.');
    }
    await db.query(
      `UPDATE product_offers SET status = $1, admin_note = $2, decided_at = now() WHERE id = $3`,
      [status, adminNote, o.id]);
    const { rows: [c] } = await db.query('SELECT user_id FROM companies WHERE id = $1', [o.company_id]);
    const name = o.product_name_ar || o.product_name;
    await require('./notifications').notify(null, [c?.user_id], status === 'approved'
      ? { kind: 'offer', en: `Offer approved: ${o.percent}% off`, ar: `تمت الموافقة على عرضك: خصم ${o.percent}%`,
        body: name, link: 'offers' }
      : { kind: 'offer', en: 'Offer turned down', ar: 'تم رفض العرض',
        body: adminNote ? `${name} — ${adminNote}` : name, link: 'offers' });
    res.json(toJson(await one(o.id)));
  }));

module.exports = { router, SALE_JOIN, SALE_PRICE };
