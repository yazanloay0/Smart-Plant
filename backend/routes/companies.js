// Companies that sell on SmartPlant.
//
//   POST  /companies/register   everyone: { name, contactName, email, password, city, phone,
//                               lat, lng } (where the shop is; required)
//                               -> a company account that waits for the admin
//   GET   /companies            admin: all; a company: itself
//   PATCH /companies/:id        admin: { approved }
//   GET   /companies/public     everyone: the approved companies (logo, city,
//                               about, how many products, posts and likes)
//   GET   /companies/:id/public everyone: the company's page (name, city, phone,
//                               address, about, logo, products on sale, posts, likes)
//   PATCH /companies/me         the company itself: { name, city, phone, address, about,
//                               lat, lng } (its pin on the map; null clears it)
//   PUT   /companies/:id/logo   admin, or the company itself: { url } from POST /uploads
//                               (null removes it)
//
// An unapproved company can sign in and prepare products, but nothing it
// adds is sold until the admin approves the company and the products.

const express = require('express');
const bcrypt = require('bcryptjs');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { Refuse, handle, transaction, str } = require('./util');

const router = express.Router();

const EMAIL_RE = /^[\w.+-]+@[\w-]+(\.[\w-]+)+$/;

const SELECT = `
  SELECT c.id, c.name, c.city, c.phone, c.contact_name, c.approved, c.created_at, u.email,
         c.logo_url, c.user_id, c.about, c.address, c.lat, c.lng
  FROM companies c LEFT JOIN users u ON u.id = c.user_id`;

const toJson = (c) => ({
  id: String(c.id), name: c.name, email: c.email, city: c.city, phone: c.phone,
  contactName: c.contact_name, approved: c.approved, createdAt: c.created_at,
  logo: c.logo_url, about: c.about, address: c.address,
  lat: c.lat, lng: c.lng,
});

router.post('/register', handle('Company sign-up', async (req, res) => {
  const b = req.body || {};
  const f = {
    name: str(b.name), contactName: str(b.contactName), city: str(b.city), phone: str(b.phone),
    email: str(b.email).toLowerCase(),
  };
  if (Object.values(f).some((v) => !v)) throw new Refuse(400, 'fill_all', 'Fill in every field.');
  if (!EMAIL_RE.test(f.email)) throw new Refuse(400, 'bad_email');
  if (typeof b.password !== 'string' || b.password.length < 8) throw new Refuse(400, 'short_password');
  // The shop's pin, inside Palestine.
  const lat = Number(b.lat);
  const lng = Number(b.lng);
  if (b.lat == null || b.lng == null || !(lat > 29 && lat < 34 && lng > 34 && lng < 36)) {
    throw new Refuse(400, 'bad_pin', 'Put the pin on your shop in Palestine.');
  }

  const hash = await bcrypt.hash(b.password, 10);
  const company = await transaction(async (c) => {
    try {
      const { rows: [u] } = await c.query(
        `INSERT INTO users (role, full_name, email, password_hash, phone)
         VALUES ('vendor', $1, $2, $3, $4) RETURNING id`, [f.contactName, f.email, hash, f.phone]);
      const { rows: [co] } = await c.query(
        `INSERT INTO companies (name, city, phone, contact_name, user_id, approved, lat, lng)
         VALUES ($1, $2, $3, $4, $5, false, $6, $7) RETURNING id`,
        [f.name, f.city, f.phone, f.contactName, u.id, lat, lng]);
      return co.id;
    } catch (e) {
      if (e.code === '23505') {
        throw new Refuse(409, e.constraint === 'companies_name_key' ? 'name_taken' : 'email_taken');
      }
      throw e;
    }
  });
  const { rows } = await db.query(`${SELECT} WHERE c.id = $1`, [company]);
  res.status(201).json(toJson(rows[0]));
}));

router.get('/', requireAuth, requireRole('admin', 'vendor'), handle('Loading companies', async (req, res) => {
  const { rows } = req.auth.role === 'admin'
    ? await db.query(`${SELECT} ORDER BY c.approved, c.created_at`)
    : await db.query(`${SELECT} WHERE c.user_id = $1`, [req.auth.userId]);
  res.json(rows.map(toJson));
}));

router.patch('/me', requireAuth, requireRole('vendor'), handle('Saving company profile', async (req, res) => {
  const b = req.body || {};
  const name = str(b.name);
  if (name.length < 2) throw new Refuse(400, 'bad_name', 'Write the company name.');
  for (const k of ['about', 'address', 'city', 'phone']) {
    if (str(b[k]).length > (k === 'about' ? 600 : 120)) throw new Refuse(400, 'too_long');
  }
  // A pin inside Palestine, or none.
  const pin = b.lat == null || b.lng == null ? null : { lat: Number(b.lat), lng: Number(b.lng) };
  if (pin && !(pin.lat > 29 && pin.lat < 34 && pin.lng > 34 && pin.lng < 36)) {
    throw new Refuse(400, 'bad_pin', 'Put the pin in Palestine.');
  }
  const { rows: [c] } = await db.query('SELECT id, lat, lng FROM companies WHERE user_id = $1', [req.auth.userId]);
  if (!c) throw new Refuse(404, 'no_company');
  // Without lat/lng in the request the pin stays where it is.
  const keepPin = !('lat' in b) && !('lng' in b);
  try {
    await db.query(
      `UPDATE companies SET name = $2, city = $3, phone = $4, address = $5, about = $6,
              lat = $7, lng = $8 WHERE id = $1`,
      [c.id, name, str(b.city) || null, str(b.phone) || null, str(b.address) || null, str(b.about) || null,
        keepPin ? c.lat : pin?.lat ?? null, keepPin ? c.lng : pin?.lng ?? null]);
  } catch (e) {
    if (e.code === '23505') throw new Refuse(409, 'name_taken', 'Another company has this name.');
    throw e;
  }
  const { rows } = await db.query(`${SELECT} WHERE c.id = $1`, [c.id]);
  res.json(toJson(rows[0]));
}));

router.patch('/:id', requireAuth, requireRole('admin'), handle('Approving company', async (req, res) => {
  if (typeof req.body?.approved !== 'boolean') throw new Refuse(400, 'bad_input');
  const { rowCount } = await db.query('UPDATE companies SET approved = $1 WHERE id = $2',
    [req.body.approved, Number(req.params.id)]);
  if (rowCount === 0) throw new Refuse(404, 'not_found');
  const { rows } = await db.query(`${SELECT} WHERE c.id = $1`, [Number(req.params.id)]);
  res.json(toJson(rows[0]));
}));

const PUBLIC_SELECT = `
  SELECT c.id, c.name, c.city, c.phone, c.address, c.about, c.logo_url, c.lat, c.lng,
         (SELECT count(*)::int FROM products p
          WHERE p.company_id = c.id AND p.approved AND NOT p.archived) AS products,
         (SELECT count(*)::int FROM posts s WHERE s.company_id = c.id) AS posts,
         (SELECT count(*)::int FROM post_likes l JOIN posts s ON s.id = l.post_id
          WHERE s.company_id = c.id) AS likes
  FROM companies c`;

const publicJson = (c) => ({
  id: String(c.id), name: c.name, city: c.city, phone: c.phone, address: c.address,
  about: c.about, logo: c.logo_url, products: c.products, posts: c.posts, likes: c.likes,
  lat: c.lat, lng: c.lng,
});

router.get('/public', handle('Companies', async (_req, res) => {
  const { rows } = await db.query(`${PUBLIC_SELECT} WHERE c.approved`);
  // Companies with something to show first.
  rows.sort((a, b) => (b.products + b.posts) - (a.products + a.posts));
  res.json(rows.filter((c) => c.products > 0 || c.posts > 0).map(publicJson));
}));

router.get('/:id/public', handle('Company page', async (req, res) => {
  const { rows: [c] } = await db.query(
    `${PUBLIC_SELECT} WHERE c.id = $1 AND c.approved`, [Number(req.params.id)]);
  if (!c) throw new Refuse(404, 'not_found');
  res.json(publicJson(c));
}));

router.put('/:id/logo', requireAuth, requireRole('admin', 'vendor'), handle('Saving logo', async (req, res) => {
  const id = Number(req.params.id);
  const { rows: [c] } = await db.query('SELECT user_id FROM companies WHERE id = $1', [id]);
  if (!c) throw new Refuse(404, 'not_found');
  if (req.auth.role === 'vendor' && Number(c.user_id) !== req.auth.userId) {
    throw new Refuse(403, 'forbidden');
  }
  const url = req.body?.url ?? null;
  // Only photos uploaded to our own server.
  if (url !== null && !(typeof url === 'string' && /^\/uploads\/[\w.-]+$/.test(url))) {
    throw new Refuse(400, 'bad_logo', 'Upload the logo first.');
  }
  await db.query('UPDATE companies SET logo_url = $1 WHERE id = $2', [url, id]);
  const { rows } = await db.query(`${SELECT} WHERE c.id = $1`, [id]);
  res.json(toJson(rows[0]));
}));

module.exports = { router };
