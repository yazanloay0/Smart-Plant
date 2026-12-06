// Product reviews.
//
//   GET    /reviews                 everyone: all product reviews
//   POST   /reviews                 any signed-in customer (one review each):
//                                   { productId, stars, body }
//                                   Reviews from people who received the
//                                   product are marked verified.
//   PATCH  /reviews/:id             author: { stars, body }
//   DELETE /reviews/:id             author or admin
//   PUT    /reviews/:id/reply       company that sells the product, or admin: { body }
//   DELETE /reviews/:id/reply       same

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { Refuse, handle, str } = require('./util');

const router = express.Router();

const SELECT = `
  SELECT r.id, r.product_id, r.stars, r.body, r.created_at, r.edited_at,
         r.reply_body, r.replied_at, u.full_name AS author, c.name AS company,
         EXISTS (SELECT 1 FROM orders o JOIN order_items i ON i.order_id = o.id
                 WHERE o.customer_id = r.user_id AND o.status = 'delivered'
                   AND i.product_id = r.product_id) AS verified
  FROM product_reviews r
  JOIN users u ON u.id = r.user_id
  JOIN products p ON p.id = r.product_id
  JOIN companies c ON c.id = p.company_id`;

const toJson = (r) => ({
  id: String(r.id),
  productId: r.product_id,
  author: r.author,
  stars: r.stars,
  body: r.body,
  createdAt: r.created_at,
  editedAt: r.edited_at,
  verified: r.verified,
  reply: r.reply_body
    ? { author: r.company, body: r.reply_body, date: r.replied_at }
    : null,
});

async function one(id) {
  const { rows } = await db.query(`${SELECT} WHERE r.id = $1`, [id]);
  if (!rows[0]) throw new Refuse(404, 'not_found', 'Review not found.');
  return toJson(rows[0]);
}

function readReview(b) {
  const stars = Number(b?.stars);
  const body = str(b?.body);
  if (!Number.isInteger(stars) || stars < 1 || stars > 5) throw new Refuse(400, 'bad_stars');
  if (!body) throw new Refuse(400, 'need_text', 'Write a few words.');
  return { stars, body };
}

router.get('/', handle('Loading reviews', async (_req, res) => {
  const { rows } = await db.query(`${SELECT} ORDER BY r.created_at DESC`);
  res.json(rows.map(toJson));
}));

router.post('/', requireAuth, requireRole('customer'), handle('Adding review', async (req, res) => {
  const productId = str(req.body?.productId);
  const { stars, body } = readReview(req.body);
  const { rowCount } = await db.query('SELECT 1 FROM products WHERE id = $1', [productId]);
  if (rowCount === 0) throw new Refuse(404, 'not_found', 'Product not found.');
  try {
    const { rows: [r] } = await db.query(
      `INSERT INTO product_reviews (product_id, user_id, stars, body)
       VALUES ($1, $2, $3, $4) RETURNING id`, [productId, req.auth.userId, stars, body]);
    const { notify, companyUserOfProduct } = require('./notifications');
    await notify(null, [await companyUserOfProduct(null, productId)], {
      kind: 'review', en: `New ${stars}-star review`, ar: `تقييم جديد ${stars} نجوم`,
      body: body || '', link: 'reviews',
    });
    res.status(201).json(await one(r.id));
  } catch (e) {
    if (e.code === '23505') throw new Refuse(409, 'already_reviewed', 'You already reviewed it.');
    throw e;
  }
}));

/** The review, if the signed-in user wrote it (or is the admin, when allowed). */
async function ownReview(req, adminToo) {
  const { rows } = await db.query('SELECT * FROM product_reviews WHERE id = $1', [Number(req.params.id)]);
  const r = rows[0];
  if (!r) throw new Refuse(404, 'not_found', 'Review not found.');
  const isAuthor = Number(r.user_id) === req.auth.userId;
  if (!isAuthor && !(adminToo && req.auth.role === 'admin')) throw new Refuse(403, 'forbidden');
  return r;
}

router.patch('/:id', requireAuth, handle('Editing review', async (req, res) => {
  const r = await ownReview(req, false);
  const { stars, body } = readReview(req.body);
  await db.query(
    'UPDATE product_reviews SET stars = $1, body = $2, edited_at = now() WHERE id = $3',
    [stars, body, r.id]);
  res.json(await one(r.id));
}));

router.delete('/:id', requireAuth, handle('Deleting review', async (req, res) => {
  const r = await ownReview(req, true);
  await db.query('DELETE FROM product_reviews WHERE id = $1', [r.id]);
  res.json({ ok: true });
}));

/** The review, if the signed-in company sells the product (or admin). */
async function replyable(req) {
  const { rows } = await db.query(
    `SELECT r.id, c.user_id AS company_user FROM product_reviews r
     JOIN products p ON p.id = r.product_id JOIN companies c ON c.id = p.company_id
     WHERE r.id = $1`, [Number(req.params.id)]);
  const r = rows[0];
  if (!r) throw new Refuse(404, 'not_found', 'Review not found.');
  const isSeller = req.auth.role === 'vendor' && Number(r.company_user) === req.auth.userId;
  if (!isSeller && req.auth.role !== 'admin') throw new Refuse(403, 'forbidden');
  return r;
}

router.put('/:id/reply', requireAuth, handle('Replying', async (req, res) => {
  const r = await replyable(req);
  const body = str(req.body?.body);
  if (!body) throw new Refuse(400, 'need_text', 'Write a reply.');
  await db.query('UPDATE product_reviews SET reply_body = $1, replied_at = now() WHERE id = $2', [body, r.id]);
  res.json(await one(r.id));
}));

router.delete('/:id/reply', requireAuth, handle('Removing reply', async (req, res) => {
  const r = await replyable(req);
  await db.query('UPDATE product_reviews SET reply_body = NULL, replied_at = NULL WHERE id = $1', [r.id]);
  res.json(await one(r.id));
}));

module.exports = { router };
