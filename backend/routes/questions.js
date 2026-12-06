// Questions on products. A customer asks on the product page; the question
// goes to the company that sells the product, which answers from its
// dashboard (the admin can answer or remove any question). Everyone sees
// the questions and answers.
//
//   GET    /products/:id/questions   everyone: the product's questions, newest first
//   POST   /products/:id/questions   customer: { body }
//   GET    /questions/inbox          company: questions on its products;
//                                    admin: all (?open=1 for unanswered only)
//   POST   /questions/:id/answer     the product's company, or the admin: { answer }
//   DELETE /questions/:id            the asker while unanswered, or the admin

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole, optionalAuth } = require('./auth');
const { Refuse, handle, str } = require('./util');

const router = express.Router();

const SELECT = `
  SELECT q.id, q.product_id, q.body, q.created_at, q.answer, q.answered_at,
         q.user_id, asker.full_name AS asker_name,
         ans.full_name AS answer_name, ans.role AS answer_role,
         ac.name AS answer_company, ac.logo_url AS answer_logo,
         p.name AS product_name, COALESCE(NULLIF(p.name_ar, ''), p.name) AS product_name_ar,
         p.image_asset AS product_image, pc.user_id AS seller_user_id
  FROM product_questions q
  JOIN users asker ON asker.id = q.user_id
  JOIN products p ON p.id = q.product_id
  JOIN companies pc ON pc.id = p.company_id
  LEFT JOIN users ans ON ans.id = q.answered_by
  LEFT JOIN companies ac ON ac.user_id = q.answered_by`;

/** "Elena Haddad" -> "Elena H." (customers' full names stay private). */
const shortName = (n) => {
  const parts = String(n || '').trim().split(/\s+/);
  return parts.length > 1 ? `${parts[0]} ${parts[parts.length - 1][0]}.` : parts[0] || '';
};

const toJson = (r, me, role) => ({
  id: String(r.id),
  productId: r.product_id,
  product: { name: r.product_name, nameAr: r.product_name_ar, image: r.product_image },
  body: r.body,
  askedBy: shortName(r.asker_name),
  createdAt: r.created_at,
  answer: r.answer,
  answeredAt: r.answered_at,
  answeredBy: r.answer
    ? {
      name: r.answer_company || (r.answer_role === 'admin' ? 'SmartPlant' : r.answer_name),
      kind: r.answer_company ? 'company' : r.answer_role === 'admin' ? 'admin' : 'staff',
      logo: r.answer_logo || null,
    }
    : null,
  mine: !!me && Number(r.user_id) === me,
  canAnswer: !!me && (role === 'admin' || Number(r.seller_user_id) === me),
  canDelete: !!me && (role === 'admin' || (Number(r.user_id) === me && !r.answer)),
});

router.get('/products/:id/questions', optionalAuth, handle('Loading questions', async (req, res) => {
  const { rows } = await db.query(
    `${SELECT} WHERE q.product_id = $1 ORDER BY q.created_at DESC LIMIT 100`, [req.params.id]);
  res.json(rows.map((r) => toJson(r, req.auth?.userId, req.auth?.role)));
}));

router.post('/products/:id/questions', requireAuth, requireRole('customer'), handle('Asking', async (req, res) => {
  const body = str(req.body?.body);
  if (body.length < 3) throw new Refuse(400, 'need_text', 'Write your question.');
  if (body.length > 500) throw new Refuse(400, 'too_long', 'Keep it under 500 characters.');
  const { rowCount } = await db.query(
    'SELECT 1 FROM products WHERE id = $1 AND approved AND NOT archived', [req.params.id]);
  if (!rowCount) throw new Refuse(404, 'not_found', 'Product not found.');
  // A few questions a day per person is plenty.
  const { rows: [n] } = await db.query(
    `SELECT count(*)::int AS n FROM product_questions
     WHERE user_id = $1 AND created_at > now() - interval '1 day'`, [req.auth.userId]);
  if (n.n >= 20) throw new Refuse(429, 'too_many', 'Too many questions today.');
  const { rows: [q] } = await db.query(
    'INSERT INTO product_questions (product_id, user_id, body) VALUES ($1, $2, $3) RETURNING id',
    [req.params.id, req.auth.userId, body]);
  const { rows } = await db.query(`${SELECT} WHERE q.id = $1`, [q.id]);
  const { notify, companyUserOfProduct } = require('./notifications');
  await notify(null, [await companyUserOfProduct(null, req.params.id)], {
    kind: 'question', en: 'New question about a product', ar: 'سؤال جديد عن منتج',
    body: body.slice(0, 120), link: 'questions',
  });
  res.status(201).json(toJson(rows[0], req.auth.userId, req.auth.role));
}));

router.get('/questions/inbox', requireAuth, requireRole('vendor', 'admin'), handle('Loading inbox', async (req, res) => {
  const where = [];
  const params = [];
  if (req.auth.role === 'vendor') {
    params.push(req.auth.userId);
    where.push(`pc.user_id = $${params.length}`);
  }
  if (req.query.open === '1') where.push('q.answer IS NULL');
  const { rows } = await db.query(
    `${SELECT} ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
     ORDER BY (q.answer IS NULL) DESC, q.created_at DESC LIMIT 200`, params);
  res.json(rows.map((r) => toJson(r, req.auth.userId, req.auth.role)));
}));

async function question(id) {
  const { rows: [q] } = await db.query(`${SELECT} WHERE q.id = $1`, [Number(id)]);
  if (!q) throw new Refuse(404, 'not_found', 'Question not found.');
  return q;
}

router.post('/questions/:id/answer', requireAuth, handle('Answering', async (req, res) => {
  const q = await question(req.params.id);
  const me = req.auth.userId;
  if (req.auth.role !== 'admin' && Number(q.seller_user_id) !== me) throw new Refuse(403, 'forbidden');
  const answer = str(req.body?.answer);
  if (answer.length < 1) throw new Refuse(400, 'need_text', 'Write the answer.');
  if (answer.length > 1000) throw new Refuse(400, 'too_long', 'Keep it under 1000 characters.');
  await db.query(
    'UPDATE product_questions SET answer = $1, answered_by = $2, answered_at = now() WHERE id = $3',
    [answer, me, q.id]);
  res.json(toJson(await question(q.id), me, req.auth.role));
}));

router.delete('/questions/:id', requireAuth, handle('Removing question', async (req, res) => {
  const q = await question(req.params.id);
  const me = req.auth.userId;
  const allowed = req.auth.role === 'admin' || (Number(q.user_id) === me && !q.answer);
  if (!allowed) throw new Refuse(403, 'forbidden');
  await db.query('DELETE FROM product_questions WHERE id = $1', [q.id]);
  res.json({ ok: true });
}));

module.exports = { router };
