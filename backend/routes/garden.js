// "My garden": each customer's own plants and their care history.
//
//   GET    /garden                  my plants, newest history first
//   POST   /garden                  { name, type?, waterEveryDays?, light?, imagePath? }
//   PATCH  /garden/:id              { waterEveryDays }
//   DELETE /garden/:id
//   POST   /garden/:id/water        watered now
//   POST   /garden/:id/unwater      { previous }: take back the last watering
//   POST   /garden/:id/events       { kind: 'note' | 'diagnosis', body }

const express = require('express');
const db = require('../db');
const { requireAuth } = require('./auth');
const { Refuse, handle, transaction, str, num } = require('./util');

const router = express.Router();
router.use(requireAuth);

const LIGHTS = new Set(['low', 'medium', 'indirect', 'bright']);

const SELECT = `
  SELECT g.id, g.name, g.plant_type, g.light, g.water_every_days, g.last_watered,
         g.image_path, g.created_at,
         COALESCE(json_agg(json_build_object('kind', e.kind, 'body', e.body, 'date', e.created_at)
                           ORDER BY e.created_at DESC) FILTER (WHERE e.id IS NOT NULL), '[]') AS history
  FROM garden_plants g
  LEFT JOIN garden_events e ON e.plant_id = g.id`;

const toJson = (r) => ({
  id: String(r.id),
  name: r.name,
  type: r.plant_type,
  light: r.light,
  waterEveryDays: r.water_every_days,
  lastWatered: r.last_watered,
  imagePath: r.image_path,
  history: r.history,
});

async function one(id, userId) {
  const { rows } = await db.query(
    `${SELECT} WHERE g.id = $1 AND g.user_id = $2 GROUP BY g.id`, [id, userId]);
  if (!rows[0]) throw new Refuse(404, 'not_found', 'Plant not found.');
  return toJson(rows[0]);
}

/** Checks the plant is mine; returns its id as a number. */
async function mine(req) {
  const id = Number(req.params.id);
  const { rowCount } = await db.query(
    'SELECT 1 FROM garden_plants WHERE id = $1 AND user_id = $2', [id, req.auth.userId]);
  if (!Number.isInteger(id) || rowCount === 0) throw new Refuse(404, 'not_found', 'Plant not found.');
  return id;
}

router.get('/', handle('Loading garden', async (req, res) => {
  const { rows } = await db.query(
    `${SELECT} WHERE g.user_id = $1 GROUP BY g.id ORDER BY g.created_at, g.id`, [req.auth.userId]);
  res.json(rows.map(toJson));
}));

router.post('/', handle('Adding plant', async (req, res) => {
  const b = req.body || {};
  const name = str(b.name);
  if (!name) throw new Refuse(400, 'bad_name', 'Give the plant a name.');
  const every = num(b.waterEveryDays);
  if (every !== null && (!Number.isInteger(every) || every < 1 || every > 60)) {
    throw new Refuse(400, 'bad_schedule', 'Watering is every 1 to 60 days.');
  }
  const light = LIGHTS.has(b.light) ? b.light : null;
  const id = await transaction(async (c) => {
    const { rows: [p] } = await c.query(
      `INSERT INTO garden_plants (user_id, name, plant_type, light, water_every_days, last_watered, image_path)
       VALUES ($1, $2, $3, $4, $5, CASE WHEN $5::int IS NULL THEN NULL ELSE now() END, $6) RETURNING id`,
      [req.auth.userId, name, str(b.type) || null, light, every, str(b.imagePath) || null]);
    if (every !== null) {
      await c.query("INSERT INTO garden_events (plant_id, kind) VALUES ($1, 'watered')", [p.id]);
    }
    return p.id;
  });
  res.status(201).json(await one(id, req.auth.userId));
}));

router.patch('/:id', handle('Updating plant', async (req, res) => {
  const id = await mine(req);
  const every = num(req.body?.waterEveryDays);
  if (!Number.isInteger(every) || every < 1 || every > 60) {
    throw new Refuse(400, 'bad_schedule', 'Watering is every 1 to 60 days.');
  }
  await db.query('UPDATE garden_plants SET water_every_days = $1 WHERE id = $2', [every, id]);
  res.json(await one(id, req.auth.userId));
}));

router.delete('/:id', handle('Removing plant', async (req, res) => {
  const id = await mine(req);
  await db.query('DELETE FROM garden_plants WHERE id = $1', [id]);
  res.json({ ok: true });
}));

router.post('/:id/water', handle('Watering', async (req, res) => {
  const id = await mine(req);
  await transaction(async (c) => {
    await c.query('UPDATE garden_plants SET last_watered = now() WHERE id = $1', [id]);
    await c.query("INSERT INTO garden_events (plant_id, kind) VALUES ($1, 'watered')", [id]);
  });
  res.json(await one(id, req.auth.userId));
}));

router.post('/:id/unwater', handle('Undo watering', async (req, res) => {
  const id = await mine(req);
  const previous = req.body?.previous ? new Date(req.body.previous) : null;
  if (previous && Number.isNaN(previous.getTime())) throw new Refuse(400, 'bad_date');
  await transaction(async (c) => {
    await c.query(
      `DELETE FROM garden_events WHERE id = (
         SELECT id FROM garden_events WHERE plant_id = $1 AND kind = 'watered'
         ORDER BY created_at DESC LIMIT 1)`, [id]);
    await c.query('UPDATE garden_plants SET last_watered = $1 WHERE id = $2', [previous, id]);
  });
  res.json(await one(id, req.auth.userId));
}));

router.post('/:id/events', handle('Adding note', async (req, res) => {
  const id = await mine(req);
  const kind = req.body?.kind;
  const body = str(req.body?.body);
  if (!['note', 'diagnosis'].includes(kind) || !body) throw new Refuse(400, 'bad_event');
  await db.query('INSERT INTO garden_events (plant_id, kind, body) VALUES ($1, $2, $3)', [id, kind, body]);
  res.json(await one(id, req.auth.userId));
}));

module.exports = { router };
