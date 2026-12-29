const express = require('express');
const multer = require('multer');
const Groq = require('groq-sdk');
const db = require('../db');
const { requireAuth, optionalAuth } = require('./auth');
const { Refuse, handle, transaction, str } = require('./util');
const { aiLimit } = require('./rate_limit');
const { loadCatalog, catalogBrief, pickProducts } = require('./ai_products');
const { askAi, AiBusy } = require('./ai_chat');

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
  if (/(indirect|partial|part shade|filtered)/.test(t)) return 'indirect';
  if (/(full sun|direct sun|bright direct|full sunlight|bright light)/.test(t)) return 'bright';
  if (/(low light|shade|tolerates low)/.test(t)) return 'low';
  return 'medium';
}

const groq = process.env.GROQ_API_KEY ? new Groq({ apiKey: process.env.GROQ_API_KEY }) : null;

const MONTHS_EN = ['January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'];

/** The doctor's instructions, with today's month for seasonal advice. */
function doctorPrompt(lang) {
  const month = MONTHS_EN[new Date().getMonth()];
  return [
    'You are "the SmartPlanet plant doctor", an experienced agricultural engineer ' +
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
    '- When a photo check result is given, trust it: say which plant it is (only ' +
      'if the check names one; on PLANT UNKNOWN never guess a plant name) and ' +
      'whether it looks healthy. Then by how sure the check is: CONFIDENT -> name ' +
      'the disease as the diagnosis. LIKELY -> name it as the most likely ' +
      'diagnosis, give its full treatment, and say in one line what would confirm ' +
      'it (a sign to look for, or a closer photo). NOT SURE -> say plainly you are ' +
      'not sure yet, give the 1-2 most likely causes as possibilities, and ask for ' +
      'ONE more close photo of the sick part (top and underside of a sick leaf, or ' +
      'the stem) so it can be checked together with the first. Base the cause and ' +
      'treatment on the "About ..." notes from the check (translated, adapted to ' +
      'home gardens in Palestine) rather than generic advice. If the check has a ' +
      'yes/no question, ask it too.',
    '- For a NEW problem, use these short parts with bold titles: **التشخيص**, ' +
      '**السبب**, **العلاج** (numbered steps; for watering and home remedies say ' +
      'how much and how often), **الوقاية**. For a simple question, just answer ' +
      'in a few lines without these parts.',
    '- Give advice that fits the season and the local climate, and safe home ' +
      'options first (water, pruning, soap/neem spray) before chemicals.',
    '- NEVER give a dose, a mixing amount, a number of sprays or days between ' +
      'sprays for a pesticide, fungicide or fertiliser product: a wrong dose can ' +
      'harm people and plants. Say only "حسب التعليمات المكتوبة على العبوة" (in ' +
      'English: "follow the label") and to wear gloves and a mask. If the user ' +
      'asks for the dose, say it is on the label or to ask one of the engineers ' +
      'in the app.',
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
/** Below this it is only a possibility, not "the likely diagnosis". */
const LIKELY = 0.5;
/** Below this the plant's name is more often wrong than right. */
const PLANT_SURE = 0.5;

async function checkPhoto(images) {
  if (images.some((image) => !IMAGE_TYPES.has(image.mimetype))) {
    throw new Refuse(400, 'bad_image', 'Send a JPG, PNG or WEBP photo.');
  }
  if (!PLANT_ID_KEY) throw new Refuse(500, 'no_key', 'Plant.id API key is not configured.');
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

const VISION_MODEL = process.env.GROQ_VISION_MODEL || 'qwen/qwen3.8-27b';
const VISION_PROMPT =
  'You are a plant pathologist looking at photos of ONE plant. Answer ONLY ' +
  'with one JSON object, no other text: {"is_plant": true/false, ' +
  '"common_name": English common name or null, "latin_name": scientific ' +
  'name or null, "name_sure": 0-1 how sure you are of the plant, ' +
  '"healthy": true/false, "healthy_sure": 0-1, "problems": [up to 3 ' +
  '{"name": disease, pest or disorder in English, "sure": 0-1, ' +
  '"why": the signs you see that point to it}], "seen": one or two ' +
  'sentences on exactly what you see (spots, colours, which leaves, pests)}. ' +
  'Be honest: give low "sure" numbers when the photo is unclear.';

const unit = (x) => Math.min(1, Math.max(0, Number(x) || 0));

async function visionCheck(images) {
  if (!groq) throw new Refuse(500, 'no_key', 'No photo checker is configured.');
  let raw;
  try {
    const completion = await groq.chat.completions.create({
      model: VISION_MODEL,
      // The free tier allows about 1000 output tokens a minute.
      max_tokens: 700,
      reasoning_effort: 'none',
      messages: [{
        role: 'user',
        content: [
          { type: 'text', text: VISION_PROMPT },
          ...images.map((image) => ({
            type: 'image_url',
            image_url: { url: `data:${image.mimetype};base64,${image.buffer.toString('base64')}` },
          })),
        ],
      }],
    });
    raw = completion.choices?.[0]?.message?.content || '';
  } catch (e) {
    console.error('Vision check failed:', e.message);
    throw new Refuse(502, 'check_failed', 'Could not check the photo.');
  }
  let j;
  try {
    j = JSON.parse(raw.slice(raw.indexOf('{'), raw.lastIndexOf('}') + 1));
  } catch {
    console.error('Vision check: not JSON:', raw.slice(0, 200));
    throw new Refuse(502, 'check_failed', 'Could not check the photo.');
  }
  const problems = (Array.isArray(j.problems) ? j.problems : []).slice(0, 3)
    .filter((p) => p && str(p.name))
    .map((p) => ({
      name: str(p.name),
      probability: unit(p.sure),
      details: { description: str(p.why) || null },
    }));
  const latin = str(j.latin_name);
  const common = str(j.common_name);
  const healthy = j.healthy !== false;
  const result = {
    source: 'vision',
    seen: str(j.seen) || null,
    is_plant: { binary: j.is_plant !== false, probability: j.is_plant === false ? 0.1 : 0.9 },
    is_healthy: { binary: healthy, probability: unit(j.healthy_sure ?? 0.6) },
    disease: { suggestions: healthy && !problems.length ? [] : problems },
  };
  const plants = latin || common ? [{
    name: latin || common,
    probability: unit(j.name_sure),
    commonNames: common ? [common] : [],
    description: null,
    waterEveryDays: null,
    light: null,
    wateringTip: null,
    lightTip: null,
  }] : [];
  return { result, plants };
}

// Pl@ntNet (free, 500 photos a day) knows plant names well but not diseases.
const PLANTNET_KEY = process.env.PLANTNET_API_KEY;
const PLANTNET_TYPES = new Set(['image/jpeg', 'image/png']);

async function plantNet(images) {
  const photos = images.filter((image) => PLANTNET_TYPES.has(image.mimetype));
  if (!PLANTNET_KEY || !photos.length) return null;
  const form = new FormData();
  for (const image of photos) {
    form.append('images', new Blob([image.buffer], { type: image.mimetype }),
      image.mimetype === 'image/png' ? 'plant.png' : 'plant.jpg');
    form.append('organs', 'auto');
  }
  let list;
  try {
    const r = await fetch('https://my-api.plantnet.org/v2/identify/all?nb-results=10&lang=en&api-key=' +
      encodeURIComponent(PLANTNET_KEY), {
      method: 'POST', body: form, signal: AbortSignal.timeout(15_000),
    });
    if (r.status === 404) return []; // no plant it knows
    if (!r.ok) {
      console.error('Pl@ntNet', r.status, (await r.text()).slice(0, 200));
      return null;
    }
    list = (await r.json()).results || [];
  } catch (e) {
    // Never the address: it holds the key.
    console.error('Pl@ntNet did not answer:', e.name);
    return null;
  }
  const genusOf = (x) => x.species?.genus?.scientificNameWithoutAuthor
    || (x.species?.scientificNameWithoutAuthor || '').split(' ')[0];
  const genera = new Map();
  for (const x of list) {
    const g = genusOf(x);
    if (!g) continue;
    const seen = genera.get(g) || { sum: 0, top: x, common: [] };
    seen.sum += Number(x.score) || 0;
    seen.common.push(...(x.species.commonNames || []).slice(0, 2));
    genera.set(g, seen);
  }
  return [...genera].sort((a, b) => b[1].sum - a[1].sum).slice(0, 3).map(([genus, g]) => {
    const one = g.top.score >= PLANT_SURE || g.top.score >= g.sum * 0.7;
    return {
      name: one ? g.top.species.scientificNameWithoutAuthor : genus,
      probability: unit(g.sum),
      commonNames: one ? (g.top.species.commonNames || []) : [...new Set(g.common)].slice(0, 4),
      description: null,
      waterEveryDays: null,
      light: null,
      wateringTip: null,
      lightTip: null,
    };
  });
}

const sameGenus = (a, b) =>
  a.name.split(' ')[0].toLowerCase() === b.name.split(' ')[0].toLowerCase();

/** Without Plant.id: Pl@ntNet names the plant, the vision model its health. */
async function freeCheck(images) {
  const [named, seen] = await Promise.all([
    plantNet(images),
    visionCheck(images).catch((e) => e),
  ]);
  if (seen instanceof Error) {
    if (!named?.length) throw seen;
    // The name alone is still worth showing.
    return {
      result: { source: 'plantnet', is_plant: { binary: true, probability: 0.9 }, disease: { suggestions: [] } },
      plants: named,
    };
  }
  if (!named) return seen;
  const guess = seen.plants[0];
  if (!named.length) {
    // Pl@ntNet knows no such plant: the other name is only a guess.
    return {
      ...seen,
      plants: seen.plants.map((p) => ({ ...p, probability: Math.min(p.probability, PLANT_SURE - 0.05) })),
    };
  }
  // Two checks that agree are surer than one.
  if (guess && sameGenus(guess, named[0])) {
    named[0].probability = Math.max(named[0].probability, 0.7);
  }
  return { ...seen, plants: named };
}

/** Plant.id first; if it can't answer, the free checkers. */
async function photoCheck(images) {
  try {
    return await checkPhoto(images);
  } catch (e) {
    if (!(e instanceof Refuse) || !['check_failed', 'no_key'].includes(e.code)) throw e;
    if (!groq && !PLANTNET_KEY) throw e;
    if (PLANT_ID_KEY) console.warn('Plant.id unavailable, using the free checkers.');
    return freeCheck(images);
  }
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
  if (top && top.probability >= PLANT_SURE) {
    lines.push(`Plant: ${top.commonNames[0] || top.name} (${top.name}), ` +
      `${Math.round(top.probability * 100)}% sure.`);
  } else if (top) {
    // A low guess is usually a wrong plant; naming it only confuses.
    lines.push('PLANT UNKNOWN: the check could not tell which plant this is ' +
      `(its best guess, ${top.name}, is only ${Math.round(top.probability * 100)}%). ` +
      'Do NOT name a plant from the check. If the user said which plant it is, ' +
      'use that; otherwise ask them which plant it is.');
  }
  if (result.seen) lines.push('Seen in the photo (an AI looked at it, not a dedicated plant checker; treat its guesses with care): ' + result.seen);
  const h = result.is_healthy;
  if (h) lines.push(`Healthy: ${h.binary ? 'yes' : 'no'} (${Math.round(h.probability * 100)}%).`);
  const diseases = (result.disease?.suggestions || []).slice(0, 3);
  for (const d of diseases) {
    lines.push(`Possible problem: ${d.name} (${Math.round(d.probability * 100)}%).`);
  }
  // How sure: CONFIDENT at 80%+, LIKELY at 50-80%, NOT SURE below.
  const likeliest = diseases[0];
  if (likeliest && h && !h.binary) {
    const pct = Math.round(likeliest.probability * 100);
    lines.push(likeliest.probability >= SURE
      ? `CONFIDENT: the diagnosis is ${likeliest.name}.`
      : likeliest.probability >= LIKELY
        ? `LIKELY (${pct}%): most likely ${likeliest.name}; say it is the likely ` +
          'diagnosis, what would confirm it, and treat for it.'
        : `NOT SURE: the best guess is only ${pct}%.`);
    for (const d of diseases.slice(0, 2)) {
      if (d.probability < 0.1) continue;
      const det = d.details || {};
      const t = det.treatment || {};
      const facts = [
        det.description && `What it is: ${det.description.slice(0, 600)}`,
        t.biological?.length && `Home/biological treatment: ${t.biological.slice(0, 3).join(' ')}`,
        t.chemical?.length && `Chemical treatment: ${t.chemical.slice(0, 3).join(' ')}`,
        t.prevention?.length && `Prevention: ${t.prevention.slice(0, 3).join(' ')}`,
      ].filter(Boolean);
      if (facts.length) lines.push(`About ${d.name}:\n${facts.join('\n')}`);
    }
  }
  const q = result.disease?.question;
  if (q?.text) lines.push(`Yes/no question that would settle it: ${q.text}`);
  return lines.join('\n');
}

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
  if (photos.length) ({ result, plants } = await photoCheck(photos));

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
    const brief = catalogBrief(items, lang, message);
    try {
      const raw = await askAi(groq, [
        {
          role: 'system',
          content: brief ? `${doctorPrompt(lang)}\n\n${brief}` : doctorPrompt(lang),
        },
        ...history,
        { role: 'user', content },
      ]);
      if (raw) {
        const picked = pickProducts(raw, items, lang);
        reply = picked.text || null;
        products = picked.ids;
      }
    } catch (e) {
      console.error('Groq failed:', e.message);
      // The photo check is still worth showing without the answer.
      if (!result && e instanceof AiBusy) throw new Refuse(429, 'ai_busy', e.message);
      if (!result) throw new Refuse(502, 'ai_failed', 'The AI service request failed.');
    }
  }
  // products: ids of the store products the answer recommends.
  res.json({ health: result, plants, reply, products, photos: photos.length });
});

router.post('/doctor', optionalAuth, aiLimit, (req, res) => {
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
    const raw = await askAi(groq, [
      { role: 'system', content: CARE_PROMPT },
      { role: 'user', content: facts },
    ]);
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

const identify = handle('Identifying plant', async (req, res) => {
  if (!req.file) throw new Refuse(400, 'empty', 'Send a photo of the plant.');
  const { result, plants } = await photoCheck([req.file]);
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

router.post('/garden/identify', requireAuth, aiLimit, (req, res) => {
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

module.exports = { router, doctorPrompt, readHistory };
