// SmartPlant AI server (Node.js + Express).
//
// Two routes used by the Flutter app:
//   POST /analyze  photo of a plant  -> Plant.id health assessment (JSON)
//   POST /chat     { message }       -> { reply } from Groq
//
// Keys live in backend/.env (see .env.example). Run with `npm start`.

require('dotenv').config();

const express = require('express');
const cors = require('cors');
const compression = require('compression');
const multer = require('multer');
const Groq = require('groq-sdk');
const db = require('./db');
const auth = require('./routes/auth');
const products = require('./routes/products');
const orders = require('./routes/orders');
const garden = require('./routes/garden');
const reviews = require('./routes/reviews');
const account = require('./routes/account');
const expertRoutes = require('./routes/experts');
const companies = require('./routes/companies');
const plantcare = require('./routes/plantcare');
const perf = require('./perf');
const { loadCatalog, catalogBrief, pickProducts } = require('./routes/ai_products');

const PORT = Number(process.env.PORT) || 8000;
const HOST = process.env.HOST || '127.0.0.1';

const PLANT_ID_API_KEY = process.env.PLANT_ID_API_KEY;
const PLANT_ID_API_URL = 'https://api.plant.id/v3/health_assessment';

const GROQ_API_KEY = process.env.GROQ_API_KEY;
const GROQ_MODEL = process.env.GROQ_MODEL || 'openai/gpt-oss-120b';

const MAX_IMAGE_BYTES = 10 * 1024 * 1024;
const ALLOWED_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);

const SYSTEM_PROMPT =
  'You are SmartPlant Assistant, a helpful gardening assistant. Answer ' +
  'questions about plants, watering, plant care, soil, fertilizers, and ' +
  'common plant diseases, and help people choose plants, gifts and supplies ' +
  'from the SmartPlant store. Reply in the same language as the user (clear Modern Standard ' +
  'Arabic if they write Arabic, polite and formal). Give ' +
  'clear, practical advice. Do not claim to have diagnosed a specific plant ' +
  'disease from text alone. If a visual diagnosis is needed, invite the ' +
  'user to upload a plant photo for the separate Plant.id analysis feature. ' +
  'Keep answers clear and concise.';

const app = express();

// The Flutter web build runs on another port, so allow cross-origin calls.
// Fine for local development; restrict the origin before going online.
app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.use(compression());
app.use(perf.middleware);

// Photos stay in memory; nothing is written to disk.
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_IMAGE_BYTES },
});

const groq = GROQ_API_KEY ? new Groq({ apiKey: GROQ_API_KEY }) : null;

// Same error shape as the old Python server: { "detail": "..." }.
function fail(res, status, detail) {
  return res.status(status).json({ detail });
}

app.get('/', (_req, res) => {
  res.json({ message: 'SmartPlant Backend is running!' });
});

app.use('/auth', auth.router);
app.use('/products', products.router);
app.use('/orders', orders.router);
app.use('/garden', garden.router);
app.use('/reviews', reviews.router);
app.use('/experts', expertRoutes.experts);
app.use('/chats', expertRoutes.chats);
app.use('/visits', expertRoutes.visits);
app.use('/companies', companies.router);
app.use('/', plantcare.router); // /doctor, /garden/:id/checkups, /reminders
app.use('/', account.router); // /me, /addresses, /favorites, /cart, /coupons
app.use('/', require('./routes/news').router); // /news: farming news
app.use('/', require('./routes/posts').router); // /posts: company and engineer posts
app.use('/', require('./routes/questions').router); // product questions and answers
app.use('/', require('./routes/feedback').router); // complaints and feedback to the admin
app.use('/', require('./routes/product_offers').router); // company price offers
app.use('/', require('./routes/notifications').router); // /notifications
app.use('/', require('./routes/people').router); // /admin/customers, /couriers
// Photos from any signed-in user (garden plants, chat pictures).
app.post('/uploads', auth.requireAuth, products.photoUpload);
// Product photos uploaded by companies and the admin.
app.use('/uploads', express.static(products.UPLOAD_DIR, { maxAge: '7d' }));

// Rolling latency and memory numbers, useful from the app or a browser.
app.get('/metrics', (_req, res) => {
  res.json(perf.snapshot());
});

// ───────────────────────── Database ─────────────────────────

// Quick check that PostgreSQL is reachable and the tables exist.
app.get('/db/health', async (_req, res) => {
  try {
    const { rows } = await db.query('SELECT count(*)::int AS products FROM products');
    res.json({ ok: true, products: rows[0].products });
  } catch (error) {
    console.error('Database check failed:', error.message);
    fail(res, 503, 'Database is not reachable. Run `npm run db:setup` and check backend/.env.');
  }
});

// ───────────────────────── Plant.id: photo check ─────────────────────────

app.post('/analyze', (req, res) => {
  upload.single('image')(req, res, async (uploadError) => {
    if (uploadError) {
      if (uploadError.code === 'LIMIT_FILE_SIZE') {
        return fail(res, 413, 'Image must be smaller than 10 MB.');
      }
      return fail(res, 400, 'Could not read the uploaded image.');
    }
    if (!PLANT_ID_API_KEY) {
      return fail(res, 500, 'Plant.id API key is not configured.');
    }

    const image = req.file;
    if (!image || image.size === 0) {
      return fail(res, 400, 'The uploaded image is empty.');
    }
    if (!ALLOWED_TYPES.has(image.mimetype)) {
      return fail(res, 400, 'Please upload a JPG, PNG, or WEBP image.');
    }

    // Plant.id can take a while; give up after 45 seconds.
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 45_000);

    try {
      const url = `${PLANT_ID_API_URL}?details=description,treatment`;
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Api-Key': PLANT_ID_API_KEY,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ images: [image.buffer.toString('base64')] }),
        signal: controller.signal,
      });

      if (!response.ok) {
        const text = await response.text();
        console.error(`Plant.id returned HTTP ${response.status}: ${text.slice(0, 1000)}`);
        return fail(res, 502, 'Plant.id could not analyze the image.');
      }

      return res.json(await response.json());
    } catch (error) {
      if (error.name === 'AbortError') {
        console.error('Plant.id request timed out.');
        return fail(res, 504, 'Plant analysis timed out. Please try again.');
      }
      console.error('Plant.id connection failed:', error);
      return fail(res, 502, 'Could not connect to Plant.id.');
    } finally {
      clearTimeout(timer);
    }
  });
});

// ───────────────────────── Groq: gardening chat ─────────────────────────

app.post('/chat', async (req, res) => {
  if (!groq) {
    return fail(res, 500, 'Groq API key is not configured.');
  }

  const message = typeof req.body?.message === 'string' ? req.body.message.trim() : '';
  if (!message) {
    return fail(res, 400, 'Please enter a message.');
  }
  if (message.length > 4000) {
    return fail(res, 400, 'Message is too long (4000 characters at most).');
  }

  // The assistant suggests real products from our store (gifts, plants,
  // seeds, tools, treatments) and says which ones in "products".
  const items = await loadCatalog().catch((e) => {
    console.error('Store catalog:', e.message);
    return [];
  });
  const brief = catalogBrief(items);

  try {
    const completion = await groq.chat.completions.create({
      model: GROQ_MODEL,
      messages: [
        { role: 'system', content: brief ? `${SYSTEM_PROMPT}\n\n${brief}` : SYSTEM_PROMPT },
        { role: 'user', content: message },
      ],
    });

    const raw = completion.choices?.[0]?.message?.content;
    if (!raw) {
      console.warn('Groq returned an empty response.');
      return fail(res, 502, 'The AI returned an empty response. Please try again.');
    }
    const { text, ids } = pickProducts(raw.trim(), items);
    return res.json({ reply: text, products: ids });
  } catch (error) {
    console.error(`Groq request failed (${error.name}): ${error.message}`);
    return fail(res, 502, 'The AI service request failed. Check the backend terminal for details.');
  }
});

app.listen(PORT, HOST, () => {
  console.log(`SmartPlant backend running at http://${HOST}:${PORT}`);
  if (!PLANT_ID_API_KEY) console.warn('PLANT_ID_API_KEY is missing in backend/.env');
  if (!GROQ_API_KEY) console.warn('GROQ_API_KEY is missing in backend/.env');
  if (!process.env.JWT_SECRET) console.warn('JWT_SECRET is missing in backend/.env; sign-in will fail');
});
