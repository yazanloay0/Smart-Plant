// People the admin manages: customers and the delivery team.
//
//   GET   /admin/customers             admin, engineer: every customer with
//                                      their orders count and total spent
//   PATCH /admin/customers/:id/block   admin: { blocked } (a blocked customer
//                                      can't sign in)
//   GET   /couriers                    signed in: the delivery team (name,
//                                      phone, vehicle, zone, cities, on shift)
//   PATCH /couriers/:id/shift          admin or that courier: { onShift }

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { Refuse, handle } = require('./util');

const router = express.Router();

// ───────────────────────── Customers ─────────────────────────

router.get('/admin/customers', requireAuth, requireRole('admin', 'expert'),
  handle('Loading customers', async (req, res) => {
    const { rows } = await db.query(
      `SELECT u.id, u.full_name, u.email, u.phone, u.city, u.blocked, u.created_at,
              u.password_hash IS NULL AS google_only,
              COUNT(o.id) FILTER (WHERE o.status <> 'cancelled')::int AS orders,
              COALESCE(SUM(o.total) FILTER (WHERE o.status = 'delivered'), 0)::float AS spent,
              MAX(o.created_at) AS last_order
       FROM users u
       LEFT JOIN (
         -- Each order's bill: its lines still available, minus the
         -- discount, plus delivery.
         SELECT o.id, o.customer_id, o.status, o.created_at,
                COALESCE((SELECT SUM(oi.unit_price * oi.quantity) FROM order_items oi
                          WHERE oi.order_id = o.id AND oi.unavailable_at IS NULL), 0)
                  - o.discount + o.delivery_fee AS total
         FROM orders o
       ) o ON o.customer_id = u.id
       WHERE u.role = 'customer'
       GROUP BY u.id
       ORDER BY u.created_at DESC`);
    res.json(rows.map((u) => ({
      id: String(u.id),
      name: u.full_name,
      email: u.email,
      phone: u.phone,
      city: u.city,
      blocked: u.blocked,
      googleOnly: u.google_only,
      orders: u.orders,
      spent: Math.round(u.spent * 100) / 100,
      joined: u.created_at,
      lastOrder: u.last_order,
    })));
  }));

router.patch('/admin/customers/:id/block', requireAuth, requireRole('admin'),
  handle('Blocking customer', async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new Refuse(404, 'not_found');
    const blocked = req.body?.blocked === true;
    const { rowCount } = await db.query(
      "UPDATE users SET blocked = $1 WHERE id = $2 AND role = 'customer'", [blocked, id]);
    if (rowCount === 0) throw new Refuse(404, 'not_found', 'No customer with that id.');
    res.json({ id: String(id), blocked });
  }));

// ───────────────────────── Couriers ─────────────────────────

router.get('/couriers', requireAuth, handle('Loading couriers', async (req, res) => {
  const { rows } = await db.query(
    `SELECT u.id, u.full_name, u.full_name_ar, u.email, u.phone,
            c.vehicle_en, c.vehicle_ar, c.zone_name_en, c.zone_name_ar, c.on_shift,
            COALESCE(array_agg(cc.city ORDER BY cc.city) FILTER (WHERE cc.city IS NOT NULL), '{}') AS cities
     FROM couriers c
     JOIN users u ON u.id = c.user_id
     LEFT JOIN courier_cities cc ON cc.courier_id = c.user_id
     GROUP BY u.id, c.user_id
     ORDER BY u.id`);
  res.json(rows.map((c) => ({
    id: String(c.id),
    nameEn: c.full_name,
    nameAr: c.full_name_ar || c.full_name,
    email: c.email,
    phone: c.phone || '',
    vehicleEn: c.vehicle_en,
    vehicleAr: c.vehicle_ar,
    zoneEn: c.zone_name_en,
    zoneAr: c.zone_name_ar,
    cities: c.cities,
    onShift: c.on_shift,
  })));
}));

router.patch('/couriers/:id/shift', requireAuth,
  handle('Courier shift', async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new Refuse(404, 'not_found');
    // The admin, or the courier starting / ending their own shift.
    if (req.auth.role !== 'admin' && req.auth.userId !== id) {
      throw new Refuse(403, 'forbidden', 'Not your shift.');
    }
    const onShift = req.body?.onShift === true;
    const { rowCount } = await db.query(
      'UPDATE couriers SET on_shift = $1 WHERE user_id = $2', [onShift, id]);
    if (rowCount === 0) throw new Refuse(404, 'not_found', 'No courier with that id.');
    res.json({ id: String(id), onShift });
  }));

module.exports = { router };
