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
const multer = require('multer');
const Groq = require('groq-sdk');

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
  'common plant diseases. Reply in the same language as the user. Give ' +
  'clear, practical advice. Do not claim to have diagnosed a specific plant ' +
  'disease from text alone. If a visual diagnosis is needed, invite the ' +
  'user to upload a plant photo for the separate Plant.id analysis feature. ' +
  'Keep answers clear and concise.';

const app = express();

// The Flutter web build runs on another port, so allow cross-origin calls.
// Fine for local development; restrict the origin before going online.
app.use(cors());
app.use(express.json({ limit: '1mb' }));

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

  try {
    const completion = await groq.chat.completions.create({
      model: GROQ_MODEL,
      messages: [
        { role: 'system', content: SYSTEM_PROMPT },
        { role: 'user', content: message },
      ],
    });

    const reply = completion.choices?.[0]?.message?.content;
    if (!reply) {
      console.warn('Groq returned an empty response.');
      return fail(res, 502, 'The AI returned an empty response. Please try again.');
    }
    return res.json({ reply });
  } catch (error) {
    console.error(`Groq request failed (${error.name}): ${error.message}`);
    return fail(res, 502, 'The AI service request failed. Check the backend terminal for details.');
  }
});

app.listen(PORT, HOST, () => {
  console.log(`SmartPlant backend running at http://${HOST}:${PORT}`);
  if (!PLANT_ID_API_KEY) console.warn('PLANT_ID_API_KEY is missing in backend/.env');
  if (!GROQ_API_KEY) console.warn('GROQ_API_KEY is missing in backend/.env');
});
