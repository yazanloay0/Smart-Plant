// "Eye on the land": the 3 latest news stories about Palestinian farming,
// agricultural wells, ponds and olives, from any outlet (found through Bing
// News). Each has its photo and a link to the full story on its own site.
//
//   GET /news            the 3 stories (cached for an hour)
//   GET /news/image/:i   story i's photo, passed through our server (browsers
//                        block loading it straight from other sites). Only
//                        these stories' photos are served, nothing else.

const express = require('express');

const router = express.Router();

const QUERIES = [
  'مزارعين فلسطينيين آبار زراعية',
  'آبار زراعية الضفة الغربية',
  'مزارعين الضفة الغربية زيتون أراضي زراعية',
  'المزارعين في غزة الزراعة',
];
const UA = { 'User-Agent': 'Mozilla/5.0 (compatible; SmartPlantStudentProject/1.0)' };

// A story counts only if it is about farming AND about Palestine.
const FARMING = /زراع|مزارع|آبار|بئر|بركة|برك |زيتون|محاصيل|محصول|ري |الري|مياه الري|أراض زراعية|أراضي زراعية|دفيئ|حقول|مواشي|أغنام/;
const PALESTINE = /فلسطين|الضفة|غزة|الأغوار|القدس|نابلس|جنين|الخليل|قلقيلية|طولكرم|رام الله|بيت لحم|أريحا|طوباس|سلفيت|يطا|مسافر/;
const KEEP = 3;

let cache = { at: 0, items: [] };
let loading = null;

const pick = (xml, tag) => {
  const m = xml.match(new RegExp(`<${tag}[^>]*>([\\s\\S]*?)</${tag}>`));
  return m ? m[1].replace(/<!\[CDATA\[|\]\]>/g, '').trim() : '';
};
const decodeOnce = (s) => s
  .replace(/&nbsp;/g, ' ').replace(/&quot;/g, '"').replace(/&#0?39;/g, "'")
  .replace(/&#(\d+);/g, (_, n) => String.fromCharCode(Number(n)))
  .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
const decode = (s) => decodeOnce(decodeOnce(s))
  .replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();

/** Bing wraps the link; the real article address is in its url= parameter. */
function realLink(link) {
  try {
    const u = new URL(decodeOnce(link));
    return u.searchParams.get('url') || u.href;
  } catch {
    return null;
  }
}

/** The article's own share photo (og:image), when the page has one. */
async function photoOf(url) {
  try {
    const r = await fetch(url, { headers: UA, signal: AbortSignal.timeout(6000) });
    const html = (await r.text()).slice(0, 300000);
    const m = html.match(/<meta[^>]+property=["']og:image["'][^>]+content=["']([^"']+)/i)
      || html.match(/<meta[^>]+content=["']([^"']+)["'][^>]+property=["']og:image["']/i);
    return m ? new URL(decodeOnce(m[1]), url).href : null;
  } catch {
    return null;
  }
}

async function load() {
  const seen = new Set();
  const found = [];

  // The four searches are independent, so run them together instead of
  // waiting for one outlet list to finish before starting the next.
  const batches = await Promise.all(QUERIES.map(async (q) => {
    try {
      const r = await fetch(
        `https://www.bing.com/news/search?q=${encodeURIComponent(q)}&format=rss`,
        { headers: UA, signal: AbortSignal.timeout(7000) },
      );
      if (!r.ok) return [];
      return (await r.text()).split('<item>').slice(1);
    } catch (e) {
      console.error('News search failed:', q, e.message);
      return [];
    }
  }));

  for (const raw of batches.flat()) {
    const title = decode(pick(raw, 'title'));
    const summary = decode(pick(raw, 'description'));
    const link = realLink(pick(raw, 'link'));
    const key = title.slice(0, 40);
    if (!title || !link || seen.has(key)) continue;
    if (!FARMING.test(title + ' ' + summary) || !PALESTINE.test(title + ' ' + summary)) continue;
    seen.add(key);
    const date = pick(raw, 'pubDate');
    found.push({
      title, summary, link,
      source: decode(pick(raw, 'News:Source')) || new URL(link).hostname.replace(/^www\./, ''),
      date: date ? new Date(date).toISOString() : null,
      bingImage: decodeOnce(pick(raw, 'News:Image')) || null,
    });
  }

  found.sort((a, b) => (b.date || '').localeCompare(a.date || ''));
  const top = found.slice(0, KEEP);

  // The photos come from different sites, so fetch them together too.
  await Promise.all(top.map(async (s) => {
    s.imageRaw = (await photoOf(s.link)) || s.bingImage;
    delete s.bingImage;
  }));
  return top;
}

/** Refresh the cache once at a time; callers share the in-flight load. */
function refresh() {
  if (loading) return loading;
  loading = load()
    .then((items) => {
      if (items.length) cache = { at: Date.now(), items };
      return cache.items;
    })
    .finally(() => {
      loading = null;
    });
  return loading;
}

const forApp = (items) => items.map((s, i) => ({
  title: s.title, summary: s.summary, link: s.link, source: s.source, date: s.date,
  image: s.imageRaw ? `/news/image/${i}?v=${encodeURIComponent(s.link).slice(-12)}` : null,
}));

router.get('/news', async (_req, res) => {
  try {
    const stale =
      Date.now() - cache.at > 60 * 60 * 1000 || cache.items.length === 0;
    if (stale) {
      // With stories already cached, refresh in the background and answer
      // at once. With an empty cache, wait for one (now parallel) load.
      if (cache.items.length === 0) {
        await refresh();
      } else {
        refresh().catch(() => {});
      }
    }
    res.json(forApp(cache.items));
  } catch (e) {
    console.error('News failed:', e.message);
    res.status(503).json({ code: 'news_down', detail: 'Could not load the news.' });
  }
});

router.get('/news/image/:i', async (req, res) => {
  const story = cache.items[Number(req.params.i)];
  if (!story || !story.imageRaw) return res.status(404).end();
  try {
    const u = new URL(story.imageRaw);
    if (u.protocol !== 'https:' && u.protocol !== 'http:') return res.status(400).end();
    const r = await fetch(u, { headers: UA, signal: AbortSignal.timeout(12000) });
    const type = r.headers.get('content-type') || '';
    if (!r.ok || !type.startsWith('image/')) return res.status(502).end();
    res.set('Content-Type', type);
    res.set('Cache-Control', 'public, max-age=3600');
    res.send(Buffer.from(await r.arrayBuffer()));
  } catch {
    res.status(502).end();
  }
});

// Warm the cache at startup and keep it fresh, so the home screen never
// waits for the outside news sites.
refresh().catch(() => {});
setInterval(() => {
  refresh().catch(() => {});
}, 55 * 60 * 1000).unref();

module.exports = { router };
