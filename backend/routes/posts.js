// Posts: companies and engineers share updates (text and a photo); everyone
// sees them on the home page and on each company's page.
//
//   GET    /posts                 everyone: the latest 30 (?company=id for one
//                                 company, ?author=userId for one engineer,
//                                 ?mine=1 for the signed-in author's)
//   POST   /posts                 a company or an engineer: { body, imageUrl? }
//                                 (imageUrl from POST /uploads)
//   DELETE /posts/:id             its author, or the admin
//   POST   /posts/:id/like        anyone signed in: like / unlike (toggles)
//   GET    /posts/:id/comments    everyone: the comments, oldest first
//   POST   /posts/:id/comments    anyone signed in: { body }
//   DELETE /posts/:id/comments/:cid  the commenter, the post's author, or the admin
//
// Each post carries likes, comments (counts) and likedByMe.

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole, optionalAuth } = require('./auth');
const { Refuse, handle, str } = require('./util');

const router = express.Router();

// `me` is the signed-in user's id (0 for a visitor); Number() keeps it a
// plain number in the SQL.
const select = (me) => {
  const id = Number(me) || 0;
  return `
  SELECT p.id, p.body, p.image_url, p.created_at, p.user_id, p.company_id,
         u.role, u.full_name, c.name AS company_name, c.logo_url AS company_logo,
         e.specialty, e.photo_url AS expert_photo,
         (SELECT count(*)::int FROM post_likes l WHERE l.post_id = p.id) AS likes,
         (SELECT count(*)::int FROM post_comments k WHERE k.post_id = p.id) AS comments,
         EXISTS (SELECT 1 FROM post_likes l WHERE l.post_id = p.id AND l.user_id = ${id}) AS liked,
         (p.user_id = ${id}) AS mine
  FROM posts p
  JOIN users u ON u.id = p.user_id
  LEFT JOIN companies c ON c.id = p.company_id
  LEFT JOIN experts e ON e.user_id = p.user_id`;
};

const toJson = (r) => ({
  id: String(r.id),
  body: r.body,
  imageUrl: r.image_url,
  createdAt: r.created_at,
  likes: r.likes,
  comments: r.comments,
  likedByMe: r.liked,
  mine: r.mine ?? false,
  author: r.company_id
    ? { kind: 'company', companyId: String(r.company_id), name: r.company_name, logo: r.company_logo }
    : { kind: 'expert', userId: String(r.user_id), name: r.full_name, specialty: r.specialty || null, photo: r.expert_photo || null },
});

router.get('/posts', optionalAuth, handle('Loading posts', async (req, res) => {
  const where = [];
  const params = [];
  if (req.query.company) {
    params.push(Number(req.query.company));
    where.push(`p.company_id = $${params.length}`);
  }
  if (req.query.author) {
    params.push(Number(req.query.author));
    where.push(`p.user_id = $${params.length}`);
  }
  if (req.query.mine === '1' && req.auth) {
    params.push(req.auth.userId);
    where.push(`p.user_id = $${params.length}`);
  }
  const { rows } = await db.query(
    `${select(req.auth?.userId)} ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
     ORDER BY p.created_at DESC LIMIT 30`, params);
  res.json(rows.map(toJson));
}));

router.post('/posts', requireAuth, requireRole('vendor', 'expert'), handle('Posting', async (req, res) => {
  const body = str(req.body?.body);
  const imageUrl = req.body?.imageUrl ?? null;
  if (body.length < 2) throw new Refuse(400, 'need_text', 'Write something.');
  if (body.length > 2000) throw new Refuse(400, 'too_long', 'Keep it under 2000 characters.');
  if (imageUrl !== null && !(typeof imageUrl === 'string' && /^\/uploads\/[\w.-]+$/.test(imageUrl))) {
    throw new Refuse(400, 'bad_image', 'Upload the photo first.');
  }
  let companyId = null;
  if (req.auth.role === 'vendor') {
    const { rows: [c] } = await db.query('SELECT id, approved FROM companies WHERE user_id = $1', [req.auth.userId]);
    if (!c) throw new Refuse(403, 'no_company');
    if (!c.approved) throw new Refuse(403, 'not_approved', 'Wait for the admin to approve your company.');
    companyId = c.id;
  }
  const { rows: [p] } = await db.query(
    'INSERT INTO posts (user_id, company_id, body, image_url) VALUES ($1, $2, $3, $4) RETURNING id',
    [req.auth.userId, companyId, body, imageUrl]);
  const { rows } = await db.query(`${select(req.auth.userId)} WHERE p.id = $1`, [p.id]);
  res.status(201).json(toJson(rows[0]));
}));

router.delete('/posts/:id', requireAuth, handle('Deleting post', async (req, res) => {
  const { rows: [p] } = await db.query('SELECT user_id FROM posts WHERE id = $1', [Number(req.params.id)]);
  if (!p) throw new Refuse(404, 'not_found');
  if (Number(p.user_id) !== req.auth.userId && req.auth.role !== 'admin') throw new Refuse(403, 'forbidden');
  await db.query('DELETE FROM posts WHERE id = $1', [Number(req.params.id)]);
  res.json({ ok: true });
}));

const postExists = async (id) => {
  const { rows: [p] } = await db.query('SELECT id, user_id FROM posts WHERE id = $1', [id]);
  if (!p) throw new Refuse(404, 'not_found', 'This post is gone.');
  return p;
};

router.post('/posts/:id/like', requireAuth, handle('Liking post', async (req, res) => {
  const id = Number(req.params.id);
  await postExists(id);
  const { rowCount } = await db.query(
    'DELETE FROM post_likes WHERE post_id = $1 AND user_id = $2', [id, req.auth.userId]);
  if (!rowCount) {
    await db.query(
      'INSERT INTO post_likes (post_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
      [id, req.auth.userId]);
  }
  const { rows: [c] } = await db.query(
    'SELECT count(*)::int AS n FROM post_likes WHERE post_id = $1', [id]);
  res.json({ liked: !rowCount, likes: c.n });
}));

const COMMENT_SELECT = `
  SELECT k.id, k.body, k.created_at, k.user_id, u.full_name, u.role,
         c.name AS company_name, c.logo_url AS company_logo, p.user_id AS post_author
  FROM post_comments k
  JOIN users u ON u.id = k.user_id
  JOIN posts p ON p.id = k.post_id
  LEFT JOIN companies c ON c.user_id = k.user_id`;

const commentJson = (r, me, role) => ({
  id: String(r.id),
  body: r.body,
  createdAt: r.created_at,
  author: {
    name: r.company_name || r.full_name,
    role: r.role,
    logo: r.company_logo || null,
  },
  // Who may delete it: the commenter, the post's author, the admin.
  canDelete: !!me && (Number(r.user_id) === me || Number(r.post_author) === me || role === 'admin'),
});

router.get('/posts/:id/comments', optionalAuth, handle('Loading comments', async (req, res) => {
  const id = Number(req.params.id);
  await postExists(id);
  const { rows } = await db.query(
    `${COMMENT_SELECT} WHERE k.post_id = $1 ORDER BY k.created_at LIMIT 200`, [id]);
  res.json(rows.map((r) => commentJson(r, req.auth?.userId, req.auth?.role)));
}));

router.post('/posts/:id/comments', requireAuth, handle('Commenting', async (req, res) => {
  const id = Number(req.params.id);
  await postExists(id);
  const body = str(req.body?.body);
  if (body.length < 1) throw new Refuse(400, 'need_text', 'Write a comment.');
  if (body.length > 500) throw new Refuse(400, 'too_long', 'Keep it under 500 characters.');
  const { rows: [k] } = await db.query(
    'INSERT INTO post_comments (post_id, user_id, body) VALUES ($1, $2, $3) RETURNING id',
    [id, req.auth.userId, body]);
  const { rows } = await db.query(`${COMMENT_SELECT} WHERE k.id = $1`, [k.id]);
  res.status(201).json(commentJson(rows[0], req.auth.userId, req.auth.role));
}));

router.delete('/posts/:id/comments/:cid', requireAuth, handle('Deleting comment', async (req, res) => {
  const { rows: [k] } = await db.query(
    `SELECT k.user_id, p.user_id AS post_author FROM post_comments k
     JOIN posts p ON p.id = k.post_id WHERE k.id = $1 AND k.post_id = $2`,
    [Number(req.params.cid), Number(req.params.id)]);
  if (!k) throw new Refuse(404, 'not_found');
  const me = req.auth.userId;
  if (Number(k.user_id) !== me && Number(k.post_author) !== me && req.auth.role !== 'admin') {
    throw new Refuse(403, 'forbidden');
  }
  await db.query('DELETE FROM post_comments WHERE id = $1', [Number(req.params.cid)]);
  res.json({ ok: true });
}));

module.exports = { router };
