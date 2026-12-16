// Orders and delivery.
//
//   POST  /orders                 customer: place an order from the cart
//   GET   /orders                 customer: own orders; admin: all;
//                                 courier: assigned to them; company: orders
//                                 that include its products
//   POST  /orders/:code/cancel    customer (own, still processing) or admin
//   PATCH /orders/:code/assign    admin: { courierEmail } or null to unassign
//   PATCH /orders/:code/status    admin: { status }
//   POST  /orders/:code/pickup    the assigned courier: on the way
//   POST  /orders/:code/deliver   the assigned courier (or admin): delivered
//   POST  /orders/:code/ready     company: { ready } its part is packed (or not)
//   POST  /orders/:code/items/:id/unavailable
//                                 company: { note? } it can't supply this line;
//                                 the line leaves the bill (all lines -> cancelled)
//
// Prices, discount and delivery fee are worked out here from the database,
// never taken from the app, and stock moves in the same transaction.

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole } = require('./auth');
const { SALE_JOIN, SALE_PRICE } = require('./product_offers');
const { notify, adminIds, companyUsersOfOrder } = require('./notifications');

const router = express.Router();

const FREE_DELIVERY_FROM = 200; // shekels
const DELIVERY_FEE = 15; // shekels
const PAYMENTS = new Set(['cash_on_delivery', 'card_on_delivery']);
const STATUSES = new Set(['processing', 'shipped', 'delivered', 'cancelled']);

function fail(res, status, code, detail) {
  return res.status(status).json({ code, detail });
}

/** Thrown inside a transaction to answer with a clean error. */
class Refuse extends Error {
  constructor(status, code, detail) {
    super(detail);
    Object.assign(this, { status, code, detail });
  }
}

const money = (n) => Math.round(n * 100) / 100;

// One query for any list of orders, items included.
const SELECT = `
  SELECT o.id AS db_id, o.code, o.status, o.payment, o.created_at,
         o.picked_up_at, o.delivered_at, o.delivery_fee::float, o.discount::float,
         o.coupon_code, o.ship_label, o.ship_city, o.ship_street, o.ship_phone,
         o.ship_lat, o.ship_lng,
         cu.full_name AS customer_name, co.email AS courier_email,
         cp.title_en AS offer_en, cp.title_ar AS offer_ar,
         (SELECT json_agg(json_build_object(
                   'id', c.id::text, 'name', c.name, 'readyAt', r.ready_at)
                   ORDER BY c.name)
          FROM (SELECT DISTINCT p.company_id FROM order_items oi
                JOIN products p ON p.id = oi.product_id
                WHERE oi.order_id = o.id) x
          JOIN companies c ON c.id = x.company_id
          LEFT JOIN order_company_ready r
                 ON r.order_id = o.id AND r.company_id = c.id) AS companies,
         json_agg(json_build_object(
           'id', i.id::text, 'productId', i.product_id, 'name', i.name,
           'nameEn', ip.name, 'nameAr', ip.name_ar,
           'imageAsset', i.image_asset, 'price', i.unit_price::float, 'quantity', i.quantity,
           'variantId', i.variant_id::text, 'variantLabel', i.variant_label,
           'companyId', ip.company_id::text,
           'unavailableAt', i.unavailable_at, 'unavailableNote', i.unavailable_note)
           ORDER BY i.name, i.id) AS items
  FROM orders o
  JOIN users cu ON cu.id = o.customer_id
  LEFT JOIN users co ON co.id = o.courier_id
  LEFT JOIN coupons cp ON cp.code = o.coupon_code
  JOIN order_items i ON i.order_id = o.id
  JOIN products ip ON ip.id = i.product_id`;
const GROUP = ' GROUP BY o.id, cu.full_name, co.email, cp.title_en, cp.title_ar';

function toJson(r) {
  return {
    id: r.code,
    status: r.status,
    payment: r.payment,
    customerName: r.customer_name,
    createdAt: r.created_at,
    pickedUpAt: r.picked_up_at,
    deliveredAt: r.delivered_at,
    deliveryFee: r.delivery_fee,
    discount: r.discount,
    couponCode: r.coupon_code,
    offer: r.coupon_code ? { en: r.offer_en, ar: r.offer_ar } : null,
    courierEmail: r.courier_email,
    address: {
      label: r.ship_label,
      city: r.ship_city,
      street: r.ship_street,
      phone: r.ship_phone,
      lat: r.ship_lat,
      lng: r.ship_lng,
    },
    items: r.items,
    // Each company in the order, and when it said its part is ready.
    companies: r.companies || [],
  };
}

async function byCode(code, client = db) {
  const { rows } = await client.query(`${SELECT} WHERE o.code = $1 ${GROUP}`, [code]);
  return rows[0] ? toJson(rows[0]) : null;
}

/** Runs [work] in a transaction and answers with its order (or error). */
async function inTransaction(res, label, work, okStatus = 200) {
  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');
    const code = await work(client);
    await client.query('COMMIT');
    return res.status(okStatus).json(await byCode(code));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    if (error instanceof Refuse) return fail(res, error.status, error.code, error.detail);
    console.error(`${label} failed:`, error.message);
    return fail(res, 503, 'db_down', 'Could not save the order.');
  } finally {
    client.release();
  }
}

/** Locks the order row so two people can't change it at once. */
async function lockOrder(client, code) {
  const { rows } = await client.query('SELECT * FROM orders WHERE code = $1 FOR UPDATE', [code]);
  if (!rows[0]) throw new Refuse(404, 'not_found', 'Order not found.');
  return rows[0];
}

/** Puts the order's lines back on the shelf (lines the company didn't have stay out). */
async function restock(client, orderId) {
  await client.query(
    // One product can be on two lines (two sizes): add them up first.
    `UPDATE products p SET stock = p.stock + i.n
     FROM (SELECT product_id, sum(quantity)::int AS n FROM order_items
           WHERE order_id = $1 AND unavailable_at IS NULL GROUP BY product_id) i
     WHERE i.product_id = p.id`,
    [orderId],
  );
  await client.query(
    `UPDATE product_variants v SET stock = v.stock + i.quantity
     FROM order_items i WHERE i.order_id = $1 AND i.variant_id = v.id
       AND i.unavailable_at IS NULL`,
    [orderId],
  );
}

// ───────────────────────── Place an order ─────────────────────────

router.post('/', requireAuth, requireRole('customer'), (req, res) => {
  const b = req.body || {};
  const items = Array.isArray(b.items) ? b.items : [];
  const a = b.address || {};
  const payment = PAYMENTS.has(b.payment) ? b.payment : 'cash_on_delivery';

  // Merge repeated lines (same product and size) and check quantities.
  const qty = new Map(); // "productId|variantId" -> quantity
  for (const it of items) {
    const n = Number(it?.quantity);
    const v = it?.variantId == null || it.variantId === '' ? 0 : Number(it.variantId);
    if (typeof it?.productId !== 'string' || !Number.isInteger(n) || n < 1 || n > 99 ||
        !Number.isInteger(v) || v < 0) {
      return fail(res, 400, 'bad_items', 'Check the items in your cart.');
    }
    const key = `${it.productId}|${v}`;
    qty.set(key, (qty.get(key) || 0) + n);
  }
  if (qty.size === 0) return fail(res, 400, 'empty_cart', 'Your cart is empty.');
  for (const k of ['label', 'city', 'street', 'phone']) {
    if (typeof a[k] !== 'string' || !a[k].trim()) {
      return fail(res, 400, 'bad_address', 'Choose a delivery address.');
    }
  }

  return inTransaction(res, 'Placing order', async (client) => {
    // Lock the products so two orders can't sell the same last plant.
    const lines = [...qty].map(([key, n]) => {
      const [productId, v] = key.split('|');
      return { productId, variantId: Number(v) || null, n };
    });
    const ids = [...new Set(lines.map((l) => l.productId))];
    const { rows: products } = await client.query(
      `SELECT p.id, COALESCE(p.name_ar, p.name) AS name, p.image_asset,
              (${SALE_PRICE})::float AS price, p.stock, so.percent,
              p.approved AND NOT p.archived AS approved, c.user_id AS company_user
       FROM products p ${SALE_JOIN}
       JOIN companies c ON c.id = p.company_id
       WHERE p.id = ANY($1) FOR UPDATE OF p`,
      [ids],
    );
    const found = new Map(products.map((p) => [p.id, p]));
    const { rows: variants } = await client.query(
      `SELECT id::int, product_id, label, price::float, stock, archived FROM product_variants
       WHERE product_id = ANY($1) FOR UPDATE`, [ids]);
    let subtotal = 0;
    for (const l of lines) {
      const p = found.get(l.productId);
      if (!p || !p.approved) throw new Refuse(409, 'unavailable', `${l.productId} is no longer sold.`);
      const sizes = variants.filter((v) => v.product_id === p.id && !v.archived);
      if (l.variantId) {
        const v = sizes.find((x) => x.id === l.variantId);
        if (!v) throw new Refuse(409, 'unavailable', `That size of ${p.name} is no longer sold.`);
        if (v.stock < l.n) {
          throw new Refuse(409, 'out_of_stock', `Only ${v.stock} of ${p.name} (${v.label}) left.`);
        }
        l.label = v.label;
        l.price = p.percent ? money((v.price * (100 - p.percent)) / 100) : v.price;
      } else {
        if (sizes.length) throw new Refuse(409, 'pick_size', `Choose a size for ${p.name}.`);
        if (p.stock < l.n) {
          throw new Refuse(409, 'out_of_stock', `Only ${p.stock} of ${p.name} left.`);
        }
        l.price = p.price;
      }
      subtotal += l.price * l.n;
    }
    subtotal = money(subtotal);

    // Offers apply on their own: the best running offer this order
    // qualifies for (minimum total, first order only). Nothing to type.
    let discount = 0;
    let couponCode = null;
    const { rows: offers } = await client.query(
      `SELECT code, percent, amount::float, first_order_only FROM coupons
       WHERE starts_at <= current_date AND expires_at >= current_date
         AND min_subtotal <= $1`, [subtotal]);
    let firstOrder = null;
    for (const c of offers) {
      if (c.first_order_only) {
        if (firstOrder === null) {
          const { rowCount } = await client.query(
            "SELECT 1 FROM orders WHERE customer_id = $1 AND status <> 'cancelled' LIMIT 1",
            [req.auth.userId]);
          firstOrder = rowCount === 0;
        }
        if (!firstOrder) continue;
      }
      const d = money(Math.min(c.percent ? (subtotal * c.percent) / 100 : c.amount, subtotal));
      if (d > discount) {
        discount = d;
        couponCode = c.code;
      }
    }
    const fee = subtotal >= FREE_DELIVERY_FROM ? 0 : DELIVERY_FEE;

    const lat = Number.isFinite(Number(a.lat)) ? Number(a.lat) : null;
    const lng = Number.isFinite(Number(a.lng)) ? Number(a.lng) : null;
    // The order code ('SP-1050', ...) comes from a sequence in the database.
    const { rows: [order] } = await client.query(
      `INSERT INTO orders (customer_id, payment, ship_label, ship_city, ship_street,
                           ship_phone, ship_lat, ship_lng, delivery_fee, discount, coupon_code)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
       RETURNING id, code`,
      [req.auth.userId, payment, a.label.trim(), a.city.trim(), a.street.trim(),
        a.phone.trim(), lat, lng, fee, discount, couponCode],
    );
    const { code } = order;

    for (const l of lines) {
      const p = found.get(l.productId);
      await client.query(
        `INSERT INTO order_items (order_id, product_id, name, image_asset, unit_price, quantity,
                                  variant_id, variant_label)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
        [order.id, p.id, p.name, p.image_asset, l.price, l.n, l.variantId, l.label || null],
      );
      if (l.variantId) {
        await client.query('UPDATE product_variants SET stock = stock - $1 WHERE id = $2', [l.n, l.variantId]);
      }
      // The product's stock counts all its sizes together.
      await client.query('UPDATE products SET stock = GREATEST(stock - $1, 0) WHERE id = $2', [l.n, p.id]);
    }
    // Each company in the order hears about it, and so does the admin.
    await notify(client, products.map((p) => p.company_user), {
      kind: 'order', en: `New order ${code}`, ar: `طلب جديد ${code}`,
      body: products.map((p) => p.name).join('، '), link: `order:${code}`,
    });
    await notify(client, await adminIds(client), {
      kind: 'order', en: `New order ${code}`, ar: `طلب جديد ${code}`,
      body: `₪${money(subtotal - discount + fee)}`, link: `order:${code}`,
    });
    return code;
  }, 201);
});

// ───────────────────────── Read ─────────────────────────

router.get('/', requireAuth, async (req, res) => {
  const { role, userId } = req.auth;
  const where = {
    customer: 'WHERE o.customer_id = $1',
    courier: 'WHERE o.courier_id = $1',
    vendor: `WHERE o.id IN (SELECT oi.order_id FROM order_items oi
                            JOIN products p ON p.id = oi.product_id
                            JOIN companies c ON c.id = p.company_id
                            WHERE c.user_id = $1)`,
    admin: '',
  }[role];
  if (where === undefined) return fail(res, 403, 'forbidden', 'You do not have access to this.');
  try {
    const { rows } = await db.query(
      `${SELECT} ${where} ${GROUP} ORDER BY o.created_at DESC`,
      role === 'admin' ? [] : [userId],
    );
    return res.json(rows.map(toJson));
  } catch (error) {
    console.error('Loading orders failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not load orders.');
  }
});

// ───────────────────────── Change ─────────────────────────

router.post('/:code/cancel', requireAuth, requireRole('customer', 'admin'), (req, res) =>
  inTransaction(res, 'Cancelling order', async (client) => {
    const o = await lockOrder(client, req.params.code);
    if (req.auth.role === 'customer' && Number(o.customer_id) !== req.auth.userId) {
      throw new Refuse(404, 'not_found', 'Order not found.');
    }
    if (o.status !== 'processing') {
      throw new Refuse(409, 'too_late', 'This order is already on its way and can\'t be cancelled.');
    }
    await client.query(
      "UPDATE orders SET status = 'cancelled', courier_id = NULL WHERE id = $1",
      [o.id],
    );
    await restock(client, o.id);
    return o.code;
  }));

/** Name of user [id], for notification texts. */
async function nameOf(client, id) {
  if (id == null) return '';
  const { rows } = await client.query(
    'SELECT full_name, full_name_ar FROM users WHERE id = $1', [id]);
  return rows[0] ? { en: rows[0].full_name, ar: rows[0].full_name_ar || rows[0].full_name } : '';
}

/**
 * Tells the companies (and, on delivery, the admin) that order [o] moved
 * on. The customer's app already shows each status change of their order.
 *  - 'shipped': each company with a product in it (the courier took it).
 *  - 'delivered': each company and the admin.
 */
async function announceStep(client, o, step) {
  const link = `order:${o.code}`;
  const courier = await nameOf(client, o.courier_id);
  const by = courier ? ` — ${courier.ar}` : '';
  const companies = await companyUsersOfOrder(client, o.id);
  if (step === 'shipped') {
    await notify(client, companies, {
      kind: 'delivery', en: `Courier picked up ${o.code}`, ar: `استلم المندوب الطلب ${o.code}`,
      body: `في الطريق إلى العميل${by}`, link,
    });
  } else if (step === 'delivered') {
    await notify(client, companies, {
      kind: 'order', en: `Order ${o.code} delivered`, ar: `تم تسليم الطلب ${o.code} للعميل`,
      body: `تم التوصيل${by}`, link,
    });
    await notify(client, await adminIds(client), {
      kind: 'order', en: `Order ${o.code} delivered`, ar: `تم تسليم الطلب ${o.code}`,
      body: `تم التوصيل${by}`, link,
    });
  }
}

router.patch('/:code/assign', requireAuth, requireRole('admin'), (req, res) =>
  inTransaction(res, 'Assigning courier', async (client) => {
    const o = await lockOrder(client, req.params.code);
    if (o.status !== 'processing') {
      throw new Refuse(409, 'too_late', 'Only orders being prepared can change courier.');
    }
    let courierId = null;
    const email = req.body?.courierEmail;
    if (email) {
      const { rows } = await client.query(
        `SELECT c.user_id FROM couriers c JOIN users u ON u.id = c.user_id
         WHERE lower(u.email) = lower($1)`,
        [email],
      );
      if (!rows[0]) throw new Refuse(400, 'bad_courier', 'No courier with that email.');
      courierId = rows[0].user_id;
    }
    await client.query('UPDATE orders SET courier_id = $1 WHERE id = $2', [courierId, o.id]);
    const before = o.courier_id == null ? null : Number(o.courier_id);
    const after = courierId == null ? null : Number(courierId);
    if (after !== before) {
      // The new courier hears about the job, with where it goes.
      if (after != null) {
        await notify(client, [after], {
          kind: 'delivery', en: `New delivery: ${o.code}`, ar: `طلب توصيل جديد: ${o.code}`,
          body: `${o.ship_city} · ${o.ship_street} · ${o.ship_phone}`, link: `order:${o.code}`,
        });
      }
      // And the one it was taken from, so they don't drive there.
      if (before != null) {
        await notify(client, [before], {
          kind: 'delivery', en: `${o.code} was given to another courier`,
          ar: `أُسند الطلب ${o.code} إلى مندوب آخر`,
          body: 'لم يعد هذا الطلب ضمن مهامك.', link: `order:${o.code}`,
        });
      }
    }
    return o.code;
  }));

router.patch('/:code/status', requireAuth, requireRole('admin'), (req, res) => {
  const next = req.body?.status;
  if (!STATUSES.has(next)) return fail(res, 400, 'bad_status', 'Unknown status.');
  return inTransaction(res, 'Changing status', async (client) => {
    const o = await lockOrder(client, req.params.code);
    if (o.status === next) return o.code;
    if (o.status === 'cancelled') {
      throw new Refuse(409, 'too_late', 'A cancelled order can\'t be reopened.');
    }
    await client.query(
      `UPDATE orders SET status = $1::order_status,
         picked_up_at = CASE WHEN $1::order_status = 'shipped' THEN now()
                             WHEN $1::order_status = 'processing' THEN NULL ELSE picked_up_at END,
         delivered_at = CASE WHEN $1::order_status = 'delivered' THEN now() ELSE NULL END,
         courier_id   = CASE WHEN $1::order_status = 'cancelled' THEN NULL ELSE courier_id END
       WHERE id = $2`,
      [next, o.id],
    );
    if (next === 'cancelled') await restock(client, o.id);
    if (next === 'shipped' || next === 'delivered') await announceStep(client, o, next);
    return o.code;
  });
});

router.post('/:code/pickup', requireAuth, requireRole('courier'), (req, res) =>
  inTransaction(res, 'Pick-up', async (client) => {
    const o = await lockOrder(client, req.params.code);
    if (Number(o.courier_id) !== req.auth.userId) {
      throw new Refuse(403, 'forbidden', 'This order is assigned to another courier.');
    }
    if (o.status !== 'processing') throw new Refuse(409, 'too_late', 'Already picked up.');
    await client.query(
      "UPDATE orders SET status = 'shipped', picked_up_at = now() WHERE id = $1",
      [o.id],
    );
    await announceStep(client, o, 'shipped');
    return o.code;
  }));

router.post('/:code/deliver', requireAuth, requireRole('courier', 'admin'), (req, res) =>
  inTransaction(res, 'Delivery', async (client) => {
    const o = await lockOrder(client, req.params.code);
    if (req.auth.role === 'courier' && Number(o.courier_id) !== req.auth.userId) {
      throw new Refuse(403, 'forbidden', 'This order is assigned to another courier.');
    }
    if (o.status !== 'shipped') throw new Refuse(409, 'too_late', 'Pick the order up first.');
    await client.query(
      "UPDATE orders SET status = 'delivered', delivered_at = now() WHERE id = $1",
      [o.id],
    );
    await announceStep(client, o, 'delivered');
    return o.code;
  }));

router.post('/:code/ready', requireAuth, requireRole('vendor'), (req, res) =>
  inTransaction(res, 'Marking ready', async (client) => {
    const o = await lockOrder(client, req.params.code);
    const { rows: [c] } = await client.query(
      `SELECT c.id FROM companies c
       WHERE c.user_id = $1 AND EXISTS (
         SELECT 1 FROM order_items oi JOIN products p ON p.id = oi.product_id
         WHERE oi.order_id = $2 AND p.company_id = c.id)`,
      [req.auth.userId, o.id],
    );
    if (!c) throw new Refuse(404, 'not_found', 'Order not found.');
    if (o.status !== 'processing') {
      throw new Refuse(409, 'too_late', 'The order has already left.');
    }
    if (req.body?.ready === false) {
      await client.query(
        'DELETE FROM order_company_ready WHERE order_id = $1 AND company_id = $2', [o.id, c.id]);
    } else {
      await client.query(
        `INSERT INTO order_company_ready (order_id, company_id) VALUES ($1, $2)
         ON CONFLICT DO NOTHING`, [o.id, c.id]);
    }
    return o.code;
  }));

router.post('/:code/items/:itemId/unavailable', requireAuth, requireRole('vendor'), (req, res) =>
  inTransaction(res, 'Marking unavailable', async (client) => {
    const o = await lockOrder(client, req.params.code);
    const { rows: [line] } = await client.query(
      `SELECT i.*, c.name AS company FROM order_items i
       JOIN products p ON p.id = i.product_id
       JOIN companies c ON c.id = p.company_id
       WHERE i.id = $1 AND i.order_id = $2 AND c.user_id = $3`,
      [Number(req.params.itemId) || 0, o.id, req.auth.userId]);
    if (!line) throw new Refuse(404, 'not_found', 'Item not found.');
    if (o.status !== 'processing') throw new Refuse(409, 'too_late', 'The order has already left.');
    if (line.unavailable_at) return o.code;
    const note = typeof req.body?.note === 'string' ? req.body.note.trim().slice(0, 200) : '';
    await client.query(
      'UPDATE order_items SET unavailable_at = now(), unavailable_note = $2 WHERE id = $1',
      [line.id, note || null]);

    // What is left on the bill; nothing left -> the order is cancelled.
    const { rows: [left] } = await client.query(
      `SELECT COALESCE(sum(unit_price * quantity), 0)::float AS subtotal, count(*)::int AS n
       FROM order_items WHERE order_id = $1 AND unavailable_at IS NULL`, [o.id]);
    if (left.n === 0) {
      await client.query(
        "UPDATE orders SET status = 'cancelled', courier_id = NULL, discount = 0 WHERE id = $1", [o.id]);
    } else {
      // The offer can't take off more than what is left.
      await client.query(
        'UPDATE orders SET discount = LEAST(discount, $2) WHERE id = $1', [o.id, left.subtotal]);
    }
    const what = `${line.name}${line.variant_label ? ` (${line.variant_label})` : ''} × ${line.quantity}`;
    const ar = left.n === 0
      ? `تم إلغاء طلبك ${o.code}: المنتج غير متوفر`
      : `أحد منتجات طلبك ${o.code} غير متوفر`;
    await notify(client, [o.customer_id], {
      kind: 'unavailable', en: `An item in ${o.code} isn't available`, ar,
      body: `${what}${note ? ` — ${note}` : ''}. لن يُحتسب عليك.`, link: `order:${o.code}`,
    });
    await notify(client, await adminIds(client), {
      kind: 'unavailable', en: `${line.company}: item unavailable in ${o.code}`,
      ar: `${line.company}: منتج غير متوفر في ${o.code}`,
      body: `${what}${note ? ` — ${note}` : ''}`, link: `order:${o.code}`,
    });
    return o.code;
  }));

module.exports = { router };
