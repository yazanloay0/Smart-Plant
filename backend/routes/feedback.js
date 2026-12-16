// Complaints, suggestions and thanks sent to the SmartPlant admin. Anyone
// with an account (customer, company, engineer, courier) can write one;
// the admin reads them all, replies, and closes them.
//
//   GET    /feedback/mine       the user's own, newest first
//   POST   /feedback            { kind, subject, body, orderId? }
//   GET    /feedback            admin: all (?open=1 for not closed only)
//   POST   /feedback/:id/reply  admin: { reply, close? }
//   PATCH  /feedback/:id        admin: { closed }
//   DELETE /feedback/:id        the writer before a reply, or the admin

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { Refuse, handle, str } = require('./util');

const router = express.Router();

const KINDS = ['complaint', 'suggestion', 'praise'];

const SELECT = `
  SELECT f.*, u.full_name AS user_name, u.email AS user_email, u.role AS user_role,
         c.name AS company_name
  FROM feedback f
  JOIN users u ON u.id = f.user_id
  LEFT JOIN companies c ON c.user_id = f.user_id`;

const toJson = (f, admin) => ({
  id: String(f.id),
  kind: f.kind,
  subject: f.subject,
  body: f.body,
  orderId: f.order_id,
  createdAt: f.created_at,
  reply: f.reply,
  repliedAt: f.replied_at,
  closed: f.closed,
  // Only the admin sees who wrote it.
  ...(admin ? {
    from: {
      name: f.company_name || f.user_name,
      email: f.user_email,
      role: f.user_role,
    },
  } : {}),
});

async function one(id) {
  const { rows: [f] } = await db.query(`${SELECT} WHERE f.id = $1`, [Number(id)]);
  if (!f) throw new Refuse(404, 'not_found', 'Not found.');
  return f;
}

router.get('/feedback/mine', requireAuth, handle('Loading feedback', async (req, res) => {
  const { rows } = await db.query(
    `${SELECT} WHERE f.user_id = $1 ORDER BY f.created_at DESC LIMIT 100`, [req.auth.userId]);
  res.json(rows.map((f) => toJson(f, false)));
}));

router.post('/feedback', requireAuth, handle('Sending feedback', async (req, res) => {
  const b = req.body || {};
  const kind = str(b.kind);
  const subject = str(b.subject);
  const body = str(b.body);
  const orderId = str(b.orderId) || null;
  if (!KINDS.includes(kind)) throw new Refuse(400, 'bad_kind');
  if (subject.length < 3) throw new Refuse(400, 'need_subject', 'Write a short title.');
  if (subject.length > 120) throw new Refuse(400, 'too_long');
  if (body.length < 10) throw new Refuse(400, 'need_text', 'Tell us a bit more.');
  if (body.length > 2000) throw new Refuse(400, 'too_long');
  if (orderId && orderId.length > 40) throw new Refuse(400, 'bad_order');
  const { rows: [n] } = await db.query(
    `SELECT count(*)::int AS n FROM feedback
     WHERE user_id = $1 AND created_at > now() - interval '1 day'`, [req.auth.userId]);
  if (n.n >= 10) throw new Refuse(429, 'too_many', 'Too many today.');
  const { rows: [f] } = await db.query(
    `INSERT INTO feedback (user_id, kind, subject, body, order_id)
     VALUES ($1, $2, $3, $4, $5) RETURNING id`,
    [req.auth.userId, kind, subject, body, orderId]);
  res.status(201).json(toJson(await one(f.id), false));
}));

router.get('/feedback', requireAuth, requireRole('admin'), handle('Loading feedback', async (req, res) => {
  const { rows } = await db.query(
    `${SELECT} ${req.query.open === '1' ? 'WHERE NOT f.closed' : ''}
     ORDER BY f.closed, (f.reply IS NULL) DESC, f.created_at DESC LIMIT 300`);
  res.json(rows.map((f) => toJson(f, true)));
}));

router.post('/feedback/:id/reply', requireAuth, requireRole('admin'), handle('Replying', async (req, res) => {
  const f = await one(req.params.id);
  const reply = str(req.body?.reply);
  if (reply.length < 1) throw new Refuse(400, 'need_text', 'Write the reply.');
  if (reply.length > 2000) throw new Refuse(400, 'too_long');
  await db.query(
    `UPDATE feedback SET reply = $1, replied_by = $2, replied_at = now(),
            closed = $3 WHERE id = $4`,
    [reply, req.auth.userId, req.body?.close !== false, f.id]);
  res.json(toJson(await one(f.id), true));
}));

router.patch('/feedback/:id', requireAuth, requireRole('admin'), handle('Updating feedback', async (req, res) => {
  if (typeof req.body?.closed !== 'boolean') throw new Refuse(400, 'bad_input');
  const f = await one(req.params.id);
  await db.query('UPDATE feedback SET closed = $1 WHERE id = $2', [req.body.closed, f.id]);
  res.json(toJson(await one(f.id), true));
}));

router.delete('/feedback/:id', requireAuth, handle('Removing feedback', async (req, res) => {
  const f = await one(req.params.id);
  const allowed = req.auth.role === 'admin' || (Number(f.user_id) === req.auth.userId && !f.reply);
  if (!allowed) throw new Refuse(403, 'forbidden');
  await db.query('DELETE FROM feedback WHERE id = $1', [f.id]);
  res.json({ ok: true });
}));

module.exports = { router };
