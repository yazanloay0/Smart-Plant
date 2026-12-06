// The engineer: profile, reviews, chats and garden visits.
//
//   GET   /experts                     everyone: approved engineers (admin: all)
//   PATCH /experts/:id                 admin: { approved }; the engineer: { available }
//   GET   /experts/reviews             everyone: reviews of the engineers
//   POST  /experts/:id/reviews         customer: { stars, body }
//   POST  /experts/reviews/:rid/reply  the engineer: { reply } ('' removes it)
//   GET   /experts/:id/busy            everyone: taken and closed slots, next 45 days
//   PUT   /experts/me/blocked          the engineer: { day, slot, blocked } closes or opens a slot
//   PUT   /experts/me/hours            the engineer: { days: [1-7], slots: [window] } working hours
//
//   GET   /chats                       my conversations with their messages
//   POST  /chats                       customer or admin: { expertId | companyId, topic? } -> thread
//                                      (a company answers from its own account)
//   POST  /chats/:id/messages          { body?, imagePath? }
//   POST  /chats/:id/read              mark the other side's messages as read
//
//   GET   /visits                      customer: mine; engineer: mine; admin: all
//   POST  /visits                      customer: { expertId, day, slot, address, note }
//   PATCH /visits/:id                  engineer: accepted / declined / done
//                                      (done may carry a report: { diagnosis, steps,
//                                      products: [id], followUp: 'YYYY-MM-DD' });
//                                      customer: declined (cancels their request)
//
// ":id" for an engineer is their users.id.

const express = require('express');
const db = require('../db');
const { requireAuth, requireRole, optionalAuth } = require('./auth');
const { Refuse, handle, transaction, str, num } = require('./util');

const experts = express.Router();
const chats = express.Router();
const visits = express.Router();

// ───────────────────────── Engineers ─────────────────────────

const EXPERT_SELECT = `
  SELECT e.*, u.full_name, u.full_name_ar, u.email,
         COALESCE(json_agg(json_build_object('en', s.service_en, 'ar', s.service_ar) ORDER BY s.id)
                  FILTER (WHERE s.id IS NOT NULL), '[]') AS services,
         (SELECT COALESCE(round(avg(stars), 1), 0)::float FROM expert_reviews r WHERE r.expert_id = e.user_id) AS rating,
         (SELECT count(*)::int FROM expert_reviews r WHERE r.expert_id = e.user_id) AS review_count
  FROM experts e
  JOIN users u ON u.id = e.user_id
  LEFT JOIN expert_services s ON s.expert_id = e.user_id`;

const expertJson = (e) => ({
  id: String(e.user_id),
  email: e.email,
  name: { en: e.full_name, ar: e.full_name_ar || e.full_name },
  specialty: e.specialty,
  city: { en: e.city_en, ar: e.city_ar },
  yearsExperience: e.years_experience,
  bio: { en: e.bio_en, ar: e.bio_ar },
  services: e.services,
  available: e.available,
  approved: e.approved,
  rating: e.rating,
  reviewCount: e.review_count,
  photo: e.photo_url || null,
  // Weekdays (1 = Monday ... 7 = Sunday) and two-hour windows they work.
  workDays: (e.work_days || []).map(Number),
  workSlots: e.work_slots || [],
});

const SPECIALTIES = ['agronomist', 'pathologist', 'landscaper', 'irrigation', 'gardener'];

// The engineer edits their own page: { name, specialty, city, yearsExperience,
// bio, services: [text], photoUrl } (photoUrl from POST /uploads, null removes).
experts.patch('/me', requireAuth, requireRole('expert'), handle('Saving engineer profile', async (req, res) => {
  const b = req.body || {};
  const id = req.auth.userId;
  const name = str(b.name);
  const city = str(b.city);
  const bio = str(b.bio);
  const years = Number(b.yearsExperience);
  if (name.length < 3) throw new Refuse(400, 'need_name', 'Write your name.');
  if (!city) throw new Refuse(400, 'need_city', 'Write your city.');
  if (!SPECIALTIES.includes(b.specialty)) throw new Refuse(400, 'bad_specialty');
  if (!Number.isInteger(years) || years < 0 || years > 60) throw new Refuse(400, 'bad_years');
  if (bio.length > 1500) throw new Refuse(400, 'too_long', 'Keep the bio under 1500 characters.');
  const services = Array.isArray(b.services)
    ? b.services.map(str).filter((s) => s && s.length <= 120).slice(0, 12) : null;
  const photo = b.photoUrl;
  if (photo !== undefined && photo !== null
      && !(typeof photo === 'string' && /^\/uploads\/[\w.-]+$/.test(photo))) {
    throw new Refuse(400, 'bad_image', 'Upload the photo first.');
  }
  await transaction(async (client) => {
    // One language is typed; it shows in both.
    await client.query('UPDATE users SET full_name = $1, full_name_ar = $1 WHERE id = $2', [name, id]);
    await client.query(
      `UPDATE experts SET specialty = $1, city_en = $2, city_ar = $2, years_experience = $3,
              bio_en = $4, bio_ar = $4 WHERE user_id = $5`,
      [b.specialty, city, years, bio, id]);
    if (photo !== undefined) {
      await client.query('UPDATE experts SET photo_url = $1 WHERE user_id = $2', [photo, id]);
    }
    if (services) {
      await client.query('DELETE FROM expert_services WHERE expert_id = $1', [id]);
      for (const s of services) {
        await client.query(
          'INSERT INTO expert_services (expert_id, service_en, service_ar) VALUES ($1, $2, $2)', [id, s]);
      }
    }
  });
  const { rows } = await db.query(`${EXPERT_SELECT} WHERE e.user_id = $1 GROUP BY e.user_id, u.id`, [id]);
  res.json(expertJson(rows[0]));
}));

experts.get('/', optionalAuth, handle('Loading engineers', async (req, res) => {
  const where = req.auth?.role === 'admin' ? '' : 'WHERE e.approved';
  const { rows } = await db.query(`${EXPERT_SELECT} ${where} GROUP BY e.user_id, u.id ORDER BY e.user_id`);
  res.json(rows.map(expertJson));
}));

experts.patch('/:id', requireAuth, handle('Updating engineer', async (req, res) => {
  const id = Number(req.params.id);
  const b = req.body || {};
  if (req.auth.role === 'admin' && typeof b.approved === 'boolean') {
    await db.query('UPDATE experts SET approved = $1 WHERE user_id = $2', [b.approved, id]);
  } else if (req.auth.role === 'expert' && req.auth.userId === id && typeof b.available === 'boolean') {
    await db.query('UPDATE experts SET available = $1 WHERE user_id = $2', [b.available, id]);
  } else {
    throw new Refuse(403, 'forbidden');
  }
  const { rows } = await db.query(`${EXPERT_SELECT} WHERE e.user_id = $1 GROUP BY e.user_id, u.id`, [id]);
  if (!rows[0]) throw new Refuse(404, 'not_found');
  res.json(expertJson(rows[0]));
}));

const reviewJson = (r) => ({
  id: String(r.id), expertId: String(r.expert_id), author: r.full_name,
  stars: r.stars, body: r.body, createdAt: r.created_at,
  reply: r.reply || null, repliedAt: r.replied_at || null,
});

experts.post('/reviews/:rid/reply', requireAuth, requireRole('expert'), handle('Replying to review', async (req, res) => {
  const reply = str(req.body?.reply);
  if (reply.length > 800) throw new Refuse(400, 'too_long', 'Keep the reply under 800 characters.');
  const { rows } = await db.query(
    `UPDATE expert_reviews SET reply = $1, replied_at = CASE WHEN $1 IS NULL THEN NULL ELSE now() END
     WHERE id = $2 AND expert_id = $3 RETURNING id`,
    [reply || null, Number(req.params.rid), req.auth.userId]);
  if (!rows[0]) throw new Refuse(404, 'not_found');
  const { rows: [r] } = await db.query(
    'SELECT r.*, u.full_name FROM expert_reviews r JOIN users u ON u.id = r.user_id WHERE r.id = $1', [rows[0].id]);
  res.json(reviewJson(r));
}));

// ── The engineer's calendar ──

// Every two-hour window an engineer can choose to work in.
const VISIT_SLOTS = ['07:00 – 09:00', '09:00 – 11:00', '11:00 – 13:00', '13:00 – 15:00',
  '15:00 – 17:00', '17:00 – 19:00', '19:00 – 21:00'];
const isDay = (d) => typeof d === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(d);

// Who is busy when: closed slots and booked visits (no names), so the
// booking form can grey them out.
experts.get('/:id/busy', handle('Loading engineer calendar', async (req, res) => {
  const id = Number(req.params.id);
  const { rows } = await db.query(
    `SELECT to_char(day, 'YYYY-MM-DD') AS day, slot, 'blocked' AS kind FROM expert_blocked_slots
      WHERE expert_id = $1 AND day >= current_date AND day < current_date + 45
     UNION ALL
     SELECT to_char(day, 'YYYY-MM-DD'), slot, 'booked' FROM visits
      WHERE expert_id = $1 AND status IN ('pending', 'accepted')
        AND day >= current_date AND day < current_date + 45
     ORDER BY 1, 2`, [id]);
  res.json(rows);
}));

experts.put('/me/blocked', requireAuth, requireRole('expert'), handle('Saving calendar', async (req, res) => {
  const b = req.body || {};
  if (!isDay(b.day) || !VISIT_SLOTS.includes(b.slot)) throw new Refuse(400, 'bad_slot');
  if (new Date(b.day) < new Date(new Date().toDateString())) throw new Refuse(400, 'past_day');
  const id = req.auth.userId;
  if (b.blocked) {
    const { rows } = await db.query(
      `SELECT 1 FROM visits WHERE expert_id = $1 AND day = $2 AND slot = $3
         AND status IN ('pending', 'accepted')`, [id, b.day, b.slot]);
    if (rows[0]) throw new Refuse(409, 'slot_booked', 'A visit is booked at that time.');
    await db.query(
      'INSERT INTO expert_blocked_slots (expert_id, day, slot) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING',
      [id, b.day, b.slot]);
  } else {
    await db.query('DELETE FROM expert_blocked_slots WHERE expert_id = $1 AND day = $2 AND slot = $3',
      [id, b.day, b.slot]);
  }
  res.json({ day: b.day, slot: b.slot, blocked: !!b.blocked });
}));

// The engineer's working hours: customers can book only these.
experts.put('/me/hours', requireAuth, requireRole('expert'), handle('Saving working hours', async (req, res) => {
  const b = req.body || {};
  const days = [...new Set((Array.isArray(b.days) ? b.days : []).map(Number))]
    .filter((d) => Number.isInteger(d) && d >= 1 && d <= 7).sort();
  const slots = VISIT_SLOTS.filter((x) => Array.isArray(b.slots) && b.slots.includes(x));
  if (!days.length) throw new Refuse(400, 'need_days', 'Pick at least one day.');
  if (!slots.length) throw new Refuse(400, 'need_slots', 'Pick at least one time.');
  const { rows } = await db.query(
    'UPDATE experts SET work_days = $1, work_slots = $2 WHERE user_id = $3 RETURNING work_days, work_slots',
    [days, slots, req.auth.userId]);
  if (!rows[0]) throw new Refuse(404, 'not_found');
  res.json({ workDays: rows[0].work_days.map(Number), workSlots: rows[0].work_slots });
}));

experts.get('/reviews', handle('Loading engineer reviews', async (_req, res) => {
  const { rows } = await db.query(
    `SELECT r.*, u.full_name FROM expert_reviews r JOIN users u ON u.id = r.user_id
     ORDER BY r.created_at DESC`);
  res.json(rows.map(reviewJson));
}));

experts.post('/:id/reviews', requireAuth, requireRole('customer'), handle('Rating engineer', async (req, res) => {
  const expertId = Number(req.params.id);
  const stars = Number(req.body?.stars);
  const body = str(req.body?.body);
  if (!Number.isInteger(stars) || stars < 1 || stars > 5 || !body) throw new Refuse(400, 'need_text');
  // Only someone who talked to the engineer or had a visit can rate them.
  const { rowCount } = await db.query(
    `SELECT 1 FROM chat_threads WHERE expert_id = $1 AND other_id = $2
     UNION SELECT 1 FROM visits WHERE expert_id = $1 AND customer_id = $2`, [expertId, req.auth.userId]);
  if (rowCount === 0) throw new Refuse(403, 'no_contact', 'Talk to the engineer first.');
  const { rows: [r] } = await db.query(
    `INSERT INTO expert_reviews (expert_id, user_id, stars, body) VALUES ($1, $2, $3, $4)
     RETURNING *, (SELECT full_name FROM users WHERE id = $2)`, [expertId, req.auth.userId, stars, body]);
  res.status(201).json(reviewJson(r));
}));

// ───────────────────────── Chats ─────────────────────────

chats.use(requireAuth);

// A thread is between a customer (or the admin) and the "staff side": an
// engineer (expert_id) or a company (company_id, answered by its account).
const THREAD_SELECT = `
  SELECT t.id, t.expert_id, t.company_id, t.topic, t.created_at,
         o.full_name AS other_name, o.role AS other_role, ex.full_name AS expert_name,
         c.name AS company_name, c.logo_url AS company_logo,
         COALESCE(json_agg(json_build_object(
           'id', m.id, 'senderId', m.sender_id, 'body', m.body, 'imagePath', m.image_path,
           'sentAt', m.sent_at, 'readAt', m.read_at,
           'senderName', s.full_name, 'senderRole', s.role) ORDER BY m.sent_at)
           FILTER (WHERE m.id IS NOT NULL), '[]') AS messages
  FROM chat_threads t
  JOIN users o ON o.id = t.other_id
  LEFT JOIN users ex ON ex.id = t.expert_id
  LEFT JOIN companies c ON c.id = t.company_id
  LEFT JOIN chat_messages m ON m.thread_id = t.id
  LEFT JOIN users s ON s.id = m.sender_id`;
const THREAD_GROUP = 'GROUP BY t.id, o.id, ex.id, c.id';

const isStaff = (role) => role === 'expert' || role === 'vendor';

function threadJson(t, viewerId) {
  const unread = (fromStaff) => t.messages.filter(
    (m) => !m.readAt && isStaff(m.senderRole) === fromStaff).length;
  return {
    id: String(t.id),
    expertId: t.expert_id ? String(t.expert_id) : null,
    companyId: t.company_id ? String(t.company_id) : null,
    companyName: t.company_name || null,
    companyLogo: t.company_logo || null,
    withRole: t.other_role === 'admin' ? 'admin' : 'customer',
    withName: t.other_name,
    topic: t.topic,
    // Customer/admin messages the engineer (or company) hasn't read, and the reverse.
    unreadForExpert: unread(false),
    unreadForOther: unread(true),
    messages: t.messages.map((m) => ({
      from: m.senderRole === 'expert' ? 'expert'
        : m.senderRole === 'vendor' ? 'company'
          : m.senderRole === 'admin' ? 'admin' : 'customer',
      body: m.body,
      imagePath: m.imagePath,
      sentAt: m.sentAt,
      senderName: m.senderName,
      mine: Number(m.senderId) === viewerId,
    })),
  };
}

/** Where-clause for the threads the signed-in user takes part in. */
const myThreads = (role) => {
  if (role === 'expert') return 't.expert_id = $1';
  if (role === 'vendor') return 't.company_id = (SELECT id FROM companies WHERE user_id = $1)';
  return 't.other_id = $1';
};

async function thread(id, req) {
  const { rows } = await db.query(
    `${THREAD_SELECT} WHERE t.id = $2 AND ${myThreads(req.auth.role)} ${THREAD_GROUP}`,
    [req.auth.userId, id]);
  if (!rows[0]) throw new Refuse(404, 'not_found', 'Conversation not found.');
  return threadJson(rows[0], req.auth.userId);
}

chats.get('/', handle('Loading chats', async (req, res) => {
  if (!['customer', 'admin', 'expert', 'vendor'].includes(req.auth.role)) return res.json([]);
  const { rows } = await db.query(
    `${THREAD_SELECT} WHERE ${myThreads(req.auth.role)} ${THREAD_GROUP}`, [req.auth.userId]);
  return res.json(rows.map((t) => threadJson(t, req.auth.userId)));
}));

// { expertId } for an engineer, or { companyId } for a company.
chats.post('/', requireRole('customer', 'admin'), handle('Opening chat', async (req, res) => {
  const topic = str(req.body?.topic) || null;
  let t;
  if (req.body?.companyId != null) {
    const companyId = Number(req.body.companyId);
    const { rowCount } = await db.query(
      'SELECT 1 FROM companies WHERE id = $1 AND approved AND user_id IS NOT NULL', [companyId]);
    if (rowCount === 0) throw new Refuse(404, 'not_found', 'Company not found.');
    ({ rows: [t] } = await db.query(
      `INSERT INTO chat_threads (company_id, other_id, topic) VALUES ($1, $2, $3)
       ON CONFLICT (company_id, other_id) WHERE company_id IS NOT NULL
       DO UPDATE SET topic = COALESCE(chat_threads.topic, EXCLUDED.topic)
       RETURNING id`, [companyId, req.auth.userId, topic]));
  } else {
    const expertId = Number(req.body?.expertId);
    const { rowCount } = await db.query('SELECT 1 FROM experts WHERE user_id = $1 AND approved', [expertId]);
    if (rowCount === 0) throw new Refuse(404, 'not_found', 'Engineer not found.');
    ({ rows: [t] } = await db.query(
      `INSERT INTO chat_threads (expert_id, other_id, topic) VALUES ($1, $2, $3)
       ON CONFLICT (expert_id, other_id) DO UPDATE SET topic = COALESCE(chat_threads.topic, EXCLUDED.topic)
       RETURNING id`, [expertId, req.auth.userId, topic]));
  }
  res.status(201).json(await thread(t.id, req));
}));

chats.post('/:id/messages', handle('Sending message', async (req, res) => {
  const t = await thread(Number(req.params.id), req); // checks I'm in it
  const body = str(req.body?.body);
  const imagePath = str(req.body?.imagePath) || null;
  if (!body && !imagePath) throw new Refuse(400, 'need_text', 'Write a message or add a photo.');
  if (imagePath && !imagePath.startsWith('/uploads/')) throw new Refuse(400, 'bad_image');
  await db.query(
    'INSERT INTO chat_messages (thread_id, sender_id, body, image_path) VALUES ($1, $2, $3, $4)',
    [Number(t.id), req.auth.userId, body, imagePath]);
  res.status(201).json(await thread(Number(t.id), req));
}));

chats.post('/:id/read', handle('Reading chat', async (req, res) => {
  const t = await thread(Number(req.params.id), req);
  await db.query(
    'UPDATE chat_messages SET read_at = now() WHERE thread_id = $1 AND sender_id <> $2 AND read_at IS NULL',
    [Number(t.id), req.auth.userId]);
  res.json(await thread(Number(t.id), req));
}));

// ───────────────────────── Visits ─────────────────────────

visits.use(requireAuth);

const VISIT_SELECT = `
  SELECT v.*, c.full_name AS customer_name, to_char(v.follow_up, 'YYYY-MM-DD') AS follow_up_day
  FROM visits v JOIN users c ON c.id = v.customer_id`;

const visitJson = (v) => ({
  id: String(v.id),
  expertId: String(v.expert_id),
  customerName: v.customer_name,
  day: v.day,
  slot: v.slot,
  address: {
    label: v.label || 'Home', city: v.city, street: v.street, phone: v.phone, lat: v.lat, lng: v.lng,
  },
  note: v.note,
  status: v.status,
  createdAt: v.created_at,
  report: v.reported_at ? {
    diagnosis: v.report_diagnosis || '',
    steps: v.report_steps || '',
    products: v.report_products || [],
    followUp: v.follow_up_day || null,
    at: v.reported_at,
  } : null,
});

const STATUSES = new Set(['pending', 'accepted', 'declined', 'done']);

visits.get('/', handle('Loading visits', async (req, res) => {
  const where = { customer: 'WHERE v.customer_id = $1', expert: 'WHERE v.expert_id = $1', admin: '' }[req.auth.role];
  if (where === undefined) return res.json([]);
  const { rows } = await db.query(`${VISIT_SELECT} ${where} ORDER BY v.day, v.slot`,
    req.auth.role === 'admin' ? [] : [req.auth.userId]);
  return res.json(rows.map(visitJson));
}));

visits.post('/', requireRole('customer'), handle('Booking visit', async (req, res) => {
  const b = req.body || {};
  const a = b.address || {};
  const day = /^\d{4}-\d{2}-\d{2}$/.test(b.day || '') ? b.day : null;
  if (!day || !str(b.slot) || !str(a.city) || !str(a.street) || !str(a.phone)) {
    throw new Refuse(400, 'bad_visit', 'Pick a day, a time and an address.');
  }
  if (new Date(day) < new Date(new Date().toDateString())) throw new Refuse(400, 'past_day');
  // Only on the engineer's working days and hours.
  const { rows: [hours] } = await db.query(
    `SELECT $2::text = ANY(work_slots) AS slot_ok,
            EXTRACT(ISODOW FROM $3::date)::int = ANY(work_days) AS day_ok
     FROM experts WHERE user_id = $1`, [Number(b.expertId), str(b.slot), day]);
  if (!hours) throw new Refuse(404, 'not_found', 'Engineer not found.');
  if (!hours.day_ok || !hours.slot_ok) {
    throw new Refuse(409, 'off_hours', 'The engineer does not work at that time.');
  }
  const { rows: closed } = await db.query(
    'SELECT 1 FROM expert_blocked_slots WHERE expert_id = $1 AND day = $2 AND slot = $3',
    [Number(b.expertId), day, str(b.slot)]);
  if (closed[0]) throw new Refuse(409, 'slot_taken', 'The engineer is not free at that time.');
  try {
    const { rows: [v] } = await db.query(
      `INSERT INTO visits (expert_id, customer_id, day, slot, label, city, street, phone, lat, lng, note)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11) RETURNING id`,
      [Number(b.expertId), req.auth.userId, day, str(b.slot), str(a.label) || 'Home', str(a.city),
        str(a.street), str(a.phone), num(a.lat), num(a.lng), str(b.note)]);
    const { rows } = await db.query(`${VISIT_SELECT} WHERE v.id = $1`, [v.id]);
    res.status(201).json(visitJson(rows[0]));
  } catch (e) {
    if (e.code === '23505') throw new Refuse(409, 'slot_taken', 'That time is already booked.');
    if (e.code === '23503') throw new Refuse(404, 'not_found', 'Engineer not found.');
    throw e;
  }
}));

visits.patch('/:id', handle('Updating visit', async (req, res) => {
  const status = req.body?.status;
  if (!STATUSES.has(status)) throw new Refuse(400, 'bad_status');
  const updated = await transaction(async (c) => {
    const { rows } = await c.query('SELECT * FROM visits WHERE id = $1 FOR UPDATE', [Number(req.params.id)]);
    const v = rows[0];
    if (!v) throw new Refuse(404, 'not_found');
    const isExpert = req.auth.role === 'expert' && Number(v.expert_id) === req.auth.userId;
    const isCustomer = req.auth.role === 'customer' && Number(v.customer_id) === req.auth.userId;
    // The customer can only call off a request; the engineer answers and closes it.
    if (!(isExpert || (isCustomer && status === 'declined' && v.status === 'pending'))) {
      throw new Refuse(403, 'forbidden');
    }
    await c.query('UPDATE visits SET status = $1 WHERE id = $2', [status, v.id]);
    const r = req.body?.report;
    if (isExpert && status === 'done' && r && typeof r === 'object') {
      const diagnosis = str(r.diagnosis);
      const steps = str(r.steps);
      if (diagnosis.length > 1500 || steps.length > 3000) throw new Refuse(400, 'too_long');
      const products = Array.isArray(r.products)
        ? [...new Set(r.products.map(String))].slice(0, 8) : [];
      const followUp = r.followUp == null || r.followUp === '' ? null : r.followUp;
      if (followUp !== null && !isDay(followUp)) throw new Refuse(400, 'bad_day');
      await c.query(
        `UPDATE visits SET report_diagnosis = $1, report_steps = $2, report_products = $3,
                follow_up = $4, reported_at = now() WHERE id = $5`,
        [diagnosis, steps, products, followUp, v.id]);
    }
    return v.id;
  }).catch((e) => {
    if (e.code === '23505') throw new Refuse(409, 'slot_taken', 'Another visit is booked at that time.');
    throw e;
  });
  const { rows } = await db.query(`${VISIT_SELECT} WHERE v.id = $1`, [updated]);
  res.json(visitJson(rows[0]));
}));

module.exports = { experts, chats, visits };
