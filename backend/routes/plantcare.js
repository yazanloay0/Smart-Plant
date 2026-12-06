// Three plant-care features:
//
//   POST /doctor                      photos (1-4 of the same plant, checked
//                                     together) and/or question -> which plant
//                                     it is, its health, an answer, and the
//                                     store products the answer recommends
//   GET  /garden/:id/checkups         a plant's photo check-ups, newest first
//   POST /garden/:id/checkups         save a check-up: { imagePath, healthy,
//                                     confidence, summary, diseases }
//   GET  /reminders                   weather reminders for my garden, from
//                                     the forecast at my default address

const express = require('express');
const multer = require('multer');
const Groq = require('groq-sdk');
const db = require('../db');
const { requireAuth, optionalAuth } = require('./auth');
const { Refuse, handle, transaction, str } = require('./util');
const { loadCatalog, catalogBrief, pickProducts } = require('./ai_products');

const router = express.Router();

const PLANT_ID_KEY = process.env.PLANT_ID_API_KEY;
const IMAGE_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 10 * 1024 * 1024 } });

// ───────────────────────── Identify a plant ─────────────────────────

/** Plant.id watering scale 1 (dry) .. 3 (wet) -> days between waterings. */
function waterDays(w) {
  if (!w || typeof w.min !== 'number') return null;
  const level = (w.min + (w.max ?? w.min)) / 2;
  if (level <= 1.3) return 14;
  if (level <= 2.3) return 7;
  return 3;
}

/** Light advice text -> one of our light levels. */
function lightLevel(text) {
  const t = (text || '').toLowerCase();
  if (!t) return null;
  // "Indirect" first: advice often says "bright, indirect light; direct sun
  // can scorch it", which mentions direct sun as a warning.
  if (/(indirect|partial|part shade|filtered)/.test(t)) return 'indirect';
  if (/(full sun|direct sun|bright direct|full sunlight|bright light)/.test(t)) return 'bright';
  if (/(low light|shade|tolerates low)/.test(t)) return 'low';
  return 'medium';
}

const groq = process.env.GROQ_API_KEY ? new Groq({ apiKey: process.env.GROQ_API_KEY }) : null;
const GROQ_MODEL = process.env.GROQ_MODEL || 'openai/gpt-oss-120b';

const MONTHS_EN = ['January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'];

/** The doctor's instructions, with today's month for seasonal advice. */
function doctorPrompt(lang) {
  const month = MONTHS_EN[new Date().getMonth()];
  return [
    'You are "the SmartPlant plant doctor", an experienced agricultural engineer ' +
      'who helps home gardeners and small farmers in Palestine (Nablus, Jenin, ' +
      'Ramallah, Hebron...). Mediterranean climate: hot dry summers, rainy winters, ' +
      `frost on some winter nights. It is now ${month}.`,
    lang === 'en'
      ? 'Answer in English.'
      : 'Answer in clear, simple Modern Standard Arabic (فصحى مبسطة), polite and ' +
        'professional, like an agricultural engineer advising a client. Write plant and disease names ' +
        'in Arabic, with the scientific name in brackets once.',
    'How to answer:',
    '- FIRST answer exactly what the user asked in their last message, with ' +
      'concrete numbers (e.g. "how often to water" -> "every 3-4 days in summer, ' +
      'once a week in winter, when the top 2 cm of soil is dry"). Answer every ' +
      'part of a question that has several parts.',
    '- Read the whole conversation: follow-up questions refer to the plant, ' +
      'problem and photo discussed before. Never ask again for anything already ' +
      'said (the plant, where it is, the symptoms). In a follow-up, do not repeat ' +
      'the whole diagnosis again; answer the new question.',
    '- When a photo check result is given, trust it: say which plant it is and ' +
      'whether it looks healthy. Name a disease as THE diagnosis only when the ' +
      'check says it is CONFIDENT (80% or more). When it says NOT SURE (below 80%), ' +
      'say plainly that you are not sure yet, give the 1-2 most likely causes as ' +
      'possibilities (not facts), and ask for ONE more close photo of the sick part ' +
      '(the top and underside of a sick leaf, or the stem) so it can be checked ' +
      'together with the first one. If the check has a yes/no question, ask it too.',
    '- For a NEW problem, use these short parts with bold titles: **التشخيص**, ' +
      '**السبب**, **العلاج** (numbered steps with amounts and timing, e.g. "مرة ' +
      'كل أسبوع لمدة 3 أسابيع"), **الوقاية**. For a simple question, just answer ' +
      'in a few lines without these parts.',
    '- Give advice that fits the season and the local climate, and safe home ' +
      'options first (water, pruning, soap/neem spray) before chemicals. With ' +
      'chemicals, say to follow the label and wear gloves.',
    '- If the information is not enough to decide, give your best guess AND ask ' +
      'ONE short question (e.g. how often they water, indoor or outside).',
    '- If the plant may be dying or the problem spreads fast, say to contact one ' +
      'of the engineers in the app.',
    '- Only talk about plants, gardening and farming. For anything else, say ' +
      'politely that you only help with plants.',
    '- Do not invent photo results that were not given. Keep it practical: ' +
      'under 220 words.',
  ].join('\n');
}

/** Past turns sent by the app: [{ role: 'user'|'assistant', text }]. */
function readHistory(raw) {
  let list;
  try {
    list = JSON.parse(raw || '[]');
  } catch {
    return [];
  }
  if (!Array.isArray(list)) return [];
  return list
    .filter((m) => m && (m.role === 'user' || m.role === 'assistant') && typeof m.text === 'string')
    .slice(-12)
    .map((m) => ({ role: m.role, content: m.text.slice(0, 2000) }))
    .filter((m) => m.content.trim());
}

/** How sure a diagnosis must be before we call it one. */
const SURE = 0.8;

/**
 * Plant.id: which plant it is AND its health, in one call. Several photos of
 * the same plant (other angles, a close-up of the sick part) are checked
 * together, which makes the result surer.
 */
async function checkPhoto(images) {
  if (!PLANT_ID_KEY) throw new Refuse(500, 'no_key', 'Plant.id API key is not configured.');
  if (images.some((image) => !IMAGE_TYPES.has(image.mimetype))) {
    throw new Refuse(400, 'bad_image', 'Send a JPG, PNG or WEBP photo.');
  }
  const url = 'https://api.plant.id/v3/identification?details=' +
    'common_names,description,watering,best_light_condition,best_watering,treatment';
  let r;
  try {
    r = await fetch(url, {
      method: 'POST',
      headers: { 'Api-Key': PLANT_ID_KEY, 'Content-Type': 'application/json' },
      // health: 'all' also checks for diseases (Plant.id reads it from the body).
      body: JSON.stringify({
        images: images.map((image) => image.buffer.toString('base64')),
        health: 'all',
      }),
      signal: AbortSignal.timeout(45_000),
    });
  } catch (e) {
    throw new Refuse(e.name === 'TimeoutError' ? 504 : 502, 'check_failed', 'Could not reach Plant.id.');
  }
  if (!r.ok) {
    console.error('Plant.id check', r.status, (await r.text()).slice(0, 300));
    throw new Refuse(502, 'check_failed', 'Plant.id could not check the photo.');
  }
  const result = (await r.json()).result || {};
  const plants = (result.classification?.suggestions || []).slice(0, 3).map((x) => {
    const d = x.details || {};
    return {
      name: x.name,
      probability: x.probability,
      commonNames: d.common_names || [],
      description: d.description?.value || null,
      waterEveryDays: waterDays(d.watering),
      light: lightLevel(d.best_light_condition),
      wateringTip: d.best_watering || null,
      lightTip: d.best_light_condition || null,
    };
  });
  return { result, plants };
}

/** The photo check written as plain text, for the AI's answer. */
function describeCheck(result, plants, photoCount = 1) {
  if (!result) return '';
  const lines = [];
  if (photoCount > 1) lines.push(`${photoCount} photos of the same plant were checked together.`);
  if (result.is_plant && result.is_plant.binary === false) {
    lines.push('The photo check says this is probably not a plant.');
  }
  const top = plants[0];
  if (top) {
    lines.push(`Plant: ${top.commonNames[0] || top.name} (${top.name}), ` +
      `${Math.round(top.probability * 100)}% sure.`);
  }
  const h = result.is_healthy;
  if (h) lines.push(`Healthy: ${h.binary ? 'yes' : 'no'} (${Math.round(h.probability * 100)}%).`);
  const diseases = (result.disease?.suggestions || []).slice(0, 3);
  for (const d of diseases) {
    lines.push(`Possible problem: ${d.name} (${Math.round(d.probability * 100)}%).`);
  }
  // Sure enough to name it? Only at 80% or more.
  const likeliest = diseases[0];
  if (likeliest && h && !h.binary) {
    lines.push(likeliest.probability >= SURE
      ? `CONFIDENT: the diagnosis is ${likeliest.name}.`
      : `NOT SURE: the best guess is only ${Math.round(likeliest.probability * 100)}% (we need 80%).`);
  }
  const q = result.disease?.question;
  if (q?.text) lines.push(`Yes/no question that would settle it: ${q.text}`);
  return lines.join('\n');
}

// POST /doctor  (multipart: "image" and/or "message")
// The plant doctor in one call: with a photo it says which plant it is and
// checks its health; with text it answers, using the photo check if there
// was one. Answers { health, plants, reply }.
const doctor = handle('Plant doctor', async (req, res) => {
  const typed = str(req.body?.message).slice(0, 4000);
  const photos = req.files || [];
  if (!photos.length && !typed) throw new Refuse(400, 'empty', 'Send a photo or a question.');
  const lang = req.body?.lang === 'en' ? 'en' : 'ar';
  const history = readHistory(req.body?.history);
  // A photo alone still gets an explanation, not only the raw check.
  const message = typed || (lang === 'en'
    ? 'What plant is this, is it healthy, and what should I do?'
    : 'ما هذه النبتة، وهل هي سليمة، وما الذي يجب أن أفعله؟');

  let result = null;
  let plants = [];
  if (photos.length) ({ result, plants } = await checkPhoto(photos));

  let reply = null;
  let products = [];
  // Without the AI key a photo still gets its check; a question can't.
  if (!groq && typed) throw new Refuse(500, 'no_key', 'Groq API key is not configured.');
  if (groq) {
    const check = describeCheck(result, plants, photos.length);
    const content = check
      ? `Photo check result:\n${check}\n\nThe user asks: ${message}`
      : message;
    // The model recommends treatments we actually sell.
    const items = await loadCatalog().catch((e) => {
      console.error('Store catalog:', e.message);
      return [];
    });
    const brief = catalogBrief(items);
    try {
      const completion = await groq.chat.completions.create({
        model: GROQ_MODEL,
        messages: [
          {
            role: 'system',
            content: brief ? `${doctorPrompt(lang)}\n\n${brief}` : doctorPrompt(lang),
          },
          ...history,
          { role: 'user', content },
        ],
      });
      const raw = completion.choices?.[0]?.message?.content?.trim() || null;
      if (raw) {
        const picked = pickProducts(raw, items);
        reply = picked.text || null;
        products = picked.ids;
      }
    } catch (e) {
      console.error('Groq failed:', e.message);
      // The photo check is still worth showing without the answer.
      if (!result) throw new Refuse(502, 'ai_failed', 'The AI service request failed.');
    }
  }
  // products: ids of the store products the answer recommends.
  res.json({ health: result, plants, reply, products, photos: photos.length });
});

router.post('/doctor', optionalAuth, (req, res) => {
  // Up to 4 photos of the same plant, all named "image".
  upload.array('image', 4)(req, res, (error) => {
    if (error?.code === 'LIMIT_UNEXPECTED_FILE') {
      return res.status(400).json({ code: 'too_many', detail: 'Send at most 4 photos.' });
    }
    if (error?.code === 'LIMIT_FILE_SIZE') {
      return res.status(413).json({ code: 'too_big', detail: 'Photo must be under 10 MB.' });
    }
    if (error) return res.status(400).json({ code: 'bad_image', detail: 'Could not read the photo.' });
    return doctor(req, res);
  });
});

// ───────────────────────── Add a plant from a photo ─────────────────────────

const GARDEN_LIGHTS = ['low', 'medium', 'indirect', 'bright'];

const CARE_PROMPT =
  'You fill in a home-garden plant card for a Palestinian app. Given what a ' +
  'plant-identification service found, answer ONLY with one JSON object, no ' +
  'other text: {"name_ar": the name Arab plant shops really use for it (short), ' +
  'never a word-by-word translation of an English nickname; if there is no ' +
  'known Arabic name, write the genus in Arabic letters (e.g. Zamioculcas -> ' +
  '"زاميا", Spathiphyllum -> "سباثيفيلم"), ' +
  '"type_ar": what kind of plant in 2-4 Arabic words (e.g. "نبتة داخلية", ' +
  '"شجرة مثمرة", "عشبة عطرية"), "water_every_days": whole number of days ' +
  'between waterings for a pot at home in a mild climate, "light": one of ' +
  '"low","medium","indirect","bright", "tips": 3 short practical care tips ' +
  'in clear Modern Standard Arabic (water, light, soil or feeding)}.';

/** Arabic care card from the AI; null if it can't be had. */
async function careCard(top) {
  if (!groq) return null;
  const facts = [
    `Scientific name: ${top.name}`,
    `Common names: ${top.commonNames.slice(0, 5).join(', ') || 'none'}`,
    top.waterEveryDays ? `Plant.id watering suggests about every ${top.waterEveryDays} days` : '',
    top.lightTip ? `Light: ${top.lightTip}` : '',
    top.wateringTip ? `Watering: ${top.wateringTip}` : '',
  ].filter(Boolean).join('\n');
  try {
    const completion = await groq.chat.completions.create({
      model: GROQ_MODEL,
      messages: [
        { role: 'system', content: CARE_PROMPT },
        { role: 'user', content: facts },
      ],
    });
    const raw = completion.choices?.[0]?.message?.content || '';
    const json = JSON.parse(raw.slice(raw.indexOf('{'), raw.lastIndexOf('}') + 1));
    const every = Math.round(Number(json.water_every_days));
    return {
      nameAr: str(json.name_ar) || null,
      typeAr: str(json.type_ar) || null,
      waterEveryDays: every >= 1 && every <= 60 ? every : null,
      light: GARDEN_LIGHTS.includes(json.light) ? json.light : null,
      tips: Array.isArray(json.tips) ? json.tips.map(str).filter(Boolean).slice(0, 4) : [],
    };
  } catch (e) {
    console.error('Care card failed:', e.message);
    return null;
  }
}

// POST /garden/identify  (multipart "image")
// Which plant the photo shows and how to look after it, to fill the "add
// plant" form: { name, scientific, type, probability, waterEveryDays,
// light, tips, isPlant }. Nothing is saved here.
const identify = handle('Identifying plant', async (req, res) => {
  if (!req.file) throw new Refuse(400, 'empty', 'Send a photo of the plant.');
  const { result, plants } = await checkPhoto([req.file]);
  const isPlant = result?.is_plant?.binary !== false;
  const top = plants[0];
  if (!top || !isPlant) {
    return res.json({ isPlant: false });
  }
  const care = await careCard(top);
  res.json({
    isPlant: true,
    name: care?.nameAr || top.commonNames[0] || top.name,
    scientific: top.name,
    type: care?.typeAr || null,
    probability: top.probability,
    waterEveryDays: care?.waterEveryDays ?? top.waterEveryDays ?? null,
    light: care?.light ?? top.light ?? null,
    tips: care?.tips ?? [],
  });
});

router.post('/garden/identify', requireAuth, (req, res) => {
  upload.single('image')(req, res, (error) => {
    if (error?.code === 'LIMIT_FILE_SIZE') {
      return res.status(413).json({ code: 'too_big', detail: 'Photo must be under 10 MB.' });
    }
    if (error) return res.status(400).json({ code: 'bad_image', detail: 'Could not read the photo.' });
    return identify(req, res);
  });
});

// ───────────────────────── Check-up history ─────────────────────────

const checkupJson = (c) => ({
  id: String(c.id),
  imagePath: c.image_path,
  healthy: c.healthy,
  confidence: c.confidence,
  summary: c.summary,
  diseases: c.diseases,
  createdAt: c.created_at,
});

async function myPlant(req) {
  const id = Number(req.params.id);
  const { rowCount } = await db.query(
    'SELECT 1 FROM garden_plants WHERE id = $1 AND user_id = $2', [id, req.auth.userId]);
  if (!Number.isInteger(id) || rowCount === 0) throw new Refuse(404, 'not_found', 'Plant not found.');
  return id;
}

router.get('/garden/:id/checkups', requireAuth, handle('Loading check-ups', async (req, res) => {
  const id = await myPlant(req);
  const { rows } = await db.query(
    'SELECT * FROM plant_checkups WHERE plant_id = $1 ORDER BY created_at DESC', [id]);
  res.json(rows.map(checkupJson));
}));

router.post('/garden/:id/checkups', requireAuth, handle('Saving check-up', async (req, res) => {
  const id = await myPlant(req);
  const b = req.body || {};
  const imagePath = str(b.imagePath) || null;
  if (imagePath && !imagePath.startsWith('/uploads/')) throw new Refuse(400, 'bad_image');
  const summary = str(b.summary);
  if (!summary) throw new Refuse(400, 'bad_input', 'A check-up needs a result.');
  const diseases = Array.isArray(b.diseases) ? b.diseases.slice(0, 5) : [];
  const confidence = typeof b.confidence === 'number' ? b.confidence : null;
  const healthy = typeof b.healthy === 'boolean' ? b.healthy : null;

  const row = await transaction(async (c) => {
    const { rows: [k] } = await c.query(
      `INSERT INTO plant_checkups (user_id, plant_id, image_path, healthy, confidence, summary, diseases)
       VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *`,
      [req.auth.userId, id, imagePath, healthy, confidence, summary, JSON.stringify(diseases)]);
    // Also a line in the plant's history.
    await c.query("INSERT INTO garden_events (plant_id, kind, body) VALUES ($1, 'diagnosis', $2)", [id, summary]);
    return k;
  });
  res.status(201).json(checkupJson(row));
}));

// ───────────────────────── Weather reminders ─────────────────────────

const NABLUS = { lat: 32.2211, lng: 35.2544, city: 'Nablus' };
const DAY_AR = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
const DAY_EN = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

/** "today" / "tomorrow" / the day name. */
function when(i, date, ar) {
  if (i === 0) return ar ? 'اليوم' : 'today';
  if (i === 1) return ar ? 'غداً' : 'tomorrow';
  const d = new Date(`${date}T12:00:00`).getDay();
  return ar ? `يوم ${DAY_AR[d]}` : `on ${DAY_EN[d]}`;
}

/** Names joined for a sentence: "Monstera, Peace Lily". */
const names = (list, ar) => list.slice(0, 3).join(ar ? '، ' : ', ');

router.get('/reminders', requireAuth, handle('Weather reminders', async (req, res) => {
  const { rows: addr } = await db.query(
    'SELECT city, lat, lng FROM addresses WHERE user_id = $1 ORDER BY is_default DESC, id LIMIT 1',
    [req.auth.userId]);
  const place = addr[0]?.lat != null ? addr[0] : NABLUS;

  const { rows: plants } = await db.query(
    `SELECT name, water_every_days, last_watered FROM garden_plants WHERE user_id = $1`,
    [req.auth.userId]);
  if (plants.length === 0) return res.json({ city: place.city, reminders: [] });

  const url = new URL('https://api.open-meteo.com/v1/forecast');
  url.search = new URLSearchParams({
    latitude: String(place.lat), longitude: String(place.lng), timezone: 'auto', forecast_days: '3',
    daily: 'temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max',
  }).toString();
  let daily;
  try {
    const r = await fetch(url, { signal: AbortSignal.timeout(12_000) });
    if (!r.ok) throw new Error(`HTTP ${r.status}`);
    daily = (await r.json()).daily;
  } catch (e) {
    console.error('Forecast failed:', e.message);
    throw new Refuse(502, 'forecast_failed', 'Could not get the weather forecast.');
  }

  // Plants that need water within the next day or two.
  const now = Date.now();
  const dueSoon = plants
    .filter((p) => p.water_every_days && (!p.last_watered ||
      (now - new Date(p.last_watered).getTime()) / 864e5 >= p.water_every_days - 1))
    .map((p) => p.name);
  const all = plants.map((p) => p.name);

  const out = [];
  const add = (key, kind, ar, en) => out.push({ key, kind, titleAr: ar[0], bodyAr: ar[1], titleEn: en[0], bodyEn: en[1] });

  for (let i = 0; i < daily.time.length; i++) {
    const date = daily.time[i];
    const tmax = Math.round(daily.temperature_2m_max[i]);
    const tmin = Math.round(daily.temperature_2m_min[i]);
    const rain = daily.precipitation_probability_max[i] ?? 0;
    const wind = Math.round(daily.wind_speed_10m_max[i] ?? 0);

    if (tmin <= 3) {
      add(`frost-${date}`, 'frost',
        [`صقيع متوقع ${when(i, date, true)} (${tmin}°)`,
          `أدخل الأصص إلى الداخل أو غطّها ليلاً: ${names(all, true)}.`],
        [`Frost expected ${when(i, date, false)} (${tmin}°)`,
          `Bring pots inside or cover them at night: ${names(all, false)}.`]);
    }
    if (tmax >= 32) {
      const who = dueSoon.length ? dueSoon : all;
      add(`heat-${date}`, 'heat',
        [`موجة حر ${when(i, date, true)} (${tmax}°)`,
          `اروِ في الصباح الباكر أو بعد المغرب، وتجنّب وقت الظهيرة: ${names(who, true)}.`],
        [`Hot ${when(i, date, false)} (${tmax}°)`,
          `Water early morning or after sunset, not at noon: ${names(who, false)}.`]);
    }
    if (rain >= 60 && i <= 1) {
      add(`rain-${date}`, 'rain',
        [`المطر متوقع ${when(i, date, true)} (${rain}%)`,
          'أجّل ري النباتات الخارجية، فالأمطار تكفيها.'],
        [`Rain likely ${when(i, date, false)} (${rain}%)`,
          'Skip watering the outdoor plants; the rain will do it.']);
    }
    if (wind >= 40) {
      add(`wind-${date}`, 'wind',
        [`رياح قوية ${when(i, date, true)} (${wind} كم/س)`,
          'أبعد الأصص الخفيفة عن حافة الشرفة، واربط الشتلات الطويلة.'],
        [`Strong wind ${when(i, date, false)} (${wind} km/h)`,
          'Move light pots away from the balcony edge and tie tall plants.']);
    }
  }
  return res.json({ city: place.city, reminders: out });
}));

module.exports = { router };
