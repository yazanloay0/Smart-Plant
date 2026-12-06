// Notifications the server writes when something happens to an account
// (a new order for a company, an item a company can't supply, a new review...).
//
//   GET  /notifications          the signed-in user's latest 100
//   POST /notifications/read     { ids? } marks them read (all when no ids)
//
// Other route files call notify() inside their own work.

const express = require('express');
const db = require('../db');
const { requireAuth } = require('./auth');
const { handle } = require('./util');

const router = express.Router();

const toJson = (n) => ({
  id: String(n.id),
  kind: n.kind,
  title: { en: n.title_en, ar: n.title_ar },
  body: n.body,
  link: n.link,
  createdAt: n.created_at,
  read: n.read_at !== null,
});

/**
 * Writes one notification to each user in [userIds] (duplicates and nulls
 * are skipped). [client] can be a transaction; a failure is only logged so
 * it never breaks the action that caused it.
 */
async function notify(client, userIds, { kind, en, ar, body = '', link = null }) {
  const ids = [...new Set((userIds || []).filter((x) => x != null).map(Number))];
  if (!ids.length) return;
  try {
    await (client || db).query(
      `INSERT INTO notifications (user_id, kind, title_en, title_ar, body, link)
       SELECT unnest($1::bigint[]), $2, $3, $4, $5, $6`,
      [ids, kind, en, ar, String(body).slice(0, 300), link]);
  } catch (e) {
    console.error('Notification not saved:', e.message);
  }
}

/** The account of the company that sells product [productId]. */
async function companyUserOfProduct(client, productId) {
  const { rows } = await (client || db).query(
    `SELECT c.user_id FROM products p JOIN companies c ON c.id = p.company_id
     WHERE p.id = $1`, [productId]);
  return rows[0]?.user_id ?? null;
}

/** The accounts of every company with a product in order [orderId]. */
async function companyUsersOfOrder(client, orderId) {
  const { rows } = await (client || db).query(
    `SELECT DISTINCT c.user_id FROM order_items oi
     JOIN products p ON p.id = oi.product_id
     JOIN companies c ON c.id = p.company_id
     WHERE oi.order_id = $1 AND c.user_id IS NOT NULL`, [orderId]);
  return rows.map((r) => r.user_id);
}

async function adminIds(client) {
  const { rows } = await (client || db).query("SELECT id FROM users WHERE role = 'admin'");
  return rows.map((r) => r.id);
}

router.get('/notifications', requireAuth, handle('Loading notifications', async (req, res) => {
  const { rows } = await db.query(
    `SELECT * FROM notifications WHERE user_id = $1
     ORDER BY created_at DESC, id DESC LIMIT 100`, [req.auth.userId]);
  res.json(rows.map(toJson));
}));

router.post('/notifications/read', requireAuth, handle('Marking read', async (req, res) => {
  const ids = Array.isArray(req.body?.ids) ? req.body.ids.map(Number).filter(Number.isInteger) : null;
  await db.query(
    `UPDATE notifications SET read_at = now()
     WHERE user_id = $1 AND read_at IS NULL AND ($2::bigint[] IS NULL OR id = ANY($2))`,
    [req.auth.userId, ids]);
  res.json({ ok: true });
}));

module.exports = { router, notify, companyUserOfProduct, companyUsersOfOrder, adminIds };
