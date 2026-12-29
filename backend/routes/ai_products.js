const db = require('../db');

/** Everything on sale now (approved, not archived, in stock). */
async function loadCatalog() {
  const { rows } = await db.query(
    `SELECT p.id, COALESCE(NULLIF(p.name_ar, ''), p.name) AS name, p.name AS name_en, p.price, p.treats,
            p.pet_safe,
            COALESCE(array_agg(pc.category) FILTER (WHERE pc.category IS NOT NULL), '{}') AS kinds
     FROM products p
     LEFT JOIN companies c ON c.id = p.company_id
     LEFT JOIN product_categories pc ON pc.product_id = p.id
     WHERE p.approved AND c.approved AND NOT p.archived AND p.stock > 0
     GROUP BY p.id
     ORDER BY p.price`);
  return rows;
}

/** A product's name without what is in brackets: what the model reads and writes. */
const shortName = (p, lang) => {
  const name = (lang === 'en' && p.name_en) || p.name;
  return name.replace(/\s*\(.*?\)/g, '').trim() || name;
};

const PETS = /حيوان|قطط|قطة|قطتي|قطي|بسة|بسّة|بستي|كلاب|كلب|\bpets?\b|\bcats?\b|\bdogs?\b/i;

// Mint upsets cats' and dogs' stomachs, whatever its product page says.
const NOT_FOR_PETS = /نعنع|\bmint\b/i;
const harmsPets = (p) => !p.kinds?.some((k) => ['tools', 'ceramics', 'treatments', 'fertilizers'].includes(k))
  && (p.pet_safe === false || (p.pet_safe && NOT_FOR_PETS.test(`${p.name} ${p.name_en}`)));
const safeForPets = (p) => p.pet_safe === true && p.kinds?.includes('petFriendly') && !harmsPets(p);

// Each product is listed once, under the first of these it belongs to.
const GROUPS = ['treatments', 'fertilizers', 'tools', 'seeds', 'ceramics', 'trees',
  'succulents', 'indoor', 'outdoor'];

function catalogBrief(items, lang = 'ar', asked = '') {
  if (!items.length) return '';
  // Someone with a cat or a dog is never offered a plant that harms it.
  const pets = PETS.test(asked);
  const harmful = pets ? items.filter(harmsPets) : [];
  const groups = new Map();
  for (const p of items) {
    if (harmful.includes(p)) continue;
    const g = GROUPS.find((k) => p.kinds.includes(k)) || 'other';
    const notes = [
      ...p.treats,
      ...p.kinds.filter((k) => k === 'lowLight' || k === 'indoor' && g !== 'indoor'),
      safeForPets(p) ? 'pet-safe' : '',
      harmsPets(p) ? 'toxic-to-pets' : '',
    ].filter(Boolean).join(',');
    if (!groups.has(g)) groups.set(g, []);
    groups.get(g).push(`${shortName(p, lang)}${notes ? ` [${notes}]` : ''} ${Number(p.price)}`);
  }
  const lines = [...groups].map(([g, list]) => `${g}: ${list.join('; ')}`);
  return 'Our SmartPlanet store sells (name [good for] price in ILS):\n' +
    lines.join('\n') + '\n\n' +
    (harmful.length ? 'NOT safe for cats and dogs, never suggest these to this person: ' +
      `${harmful.map((p) => shortName(p, lang)).join('; ')}.\n\n` : '') +
    'When a product would help (a gift, a plant for a place, seeds, a pot, a ' +
    'tool, a fertiliser, a treatment), suggest 1 to 4 FROM THIS LIST that fit ' +
    'the need and budget, by exact name, say why, and that they are in the ' +
    'SmartPlanet store. A treatment must match the problem in its [brackets]. ' +
    'Only a plant marked pet-safe may be called safe for cats and dogs; for a ' +
    'home with pets never suggest one marked toxic-to-pets. Talk about pets ' +
    'only when the person does. The [brackets] are private notes: never write ' +
    'them, say it in plain words. ' +
    'Never make up products. If none is needed, suggest none. On the very last ' +
    'line write exactly "PRODUCTS: " and the names you suggested separated by ' +
    '";" (or "PRODUCTS: none").';
}

/** Arabic and English text in one simple spelling, to compare names. */
const plain = (s) => (s || '').toLowerCase()
  .replace(/[\u064B-\u0652\u0640]/g, '')
  .replace(/[أإآ]/g, 'ا').replace(/ى/g, 'ي').replace(/ة/g, 'ه')
  .replace(/[^\p{L}\p{N}]+/gu, ' ').trim();

/** The names of [p] without what is in brackets, in the simple spelling. */
const namesOf = (p) => [p.name, p.name_en]
  .map((n) => plain((n || '').replace(/\(.*?\)/g, ' '))).filter(Boolean);

function mentioned(text, listed, items) {
  const t = ` ${plain(text)} `;
  const supply = (p) => ['treatments', 'fertilizers', 'tools'].some((k) => p.kinds?.includes(k));
  const at = (p) => {
    const names = namesOf(p);
    const onList = listed.some((l) => names.includes(l));
    let best = -1;
    for (const name of names) {
      const words = name.split(' ').filter((w) => w.length >= 4);
      let found = t.indexOf(` ${name} `);
      if (found < 0 && onList) {
        found = words.map((w) => t.indexOf(` ${w} `)).filter((i) => i >= 0)[0] ?? -1;
      }
      // Everyday words ("زيتون") and the person's own plant need the list.
      if (found >= 0 && (onList || (supply(p) && name.includes(' ')))) {
        best = best < 0 ? found : Math.min(best, found);
      }
    }
    return best;
  };
  return items.map((p) => [p.id, at(p)]).filter(([, i]) => i >= 0)
    .sort((a, b) => a[1] - b[1]).map(([id]) => id).slice(0, 4);
}

// "1 مل في 10 لتر", "2 غم/لتر", "½ ml per litre", "300 مل لكل دونم"...
const NUM = '(?:\\d+(?:[.,\\/]\\d+)?|[½¼¾٠-٩]+)';
const RANGE = `${NUM}(?:\\s*[-–—‑]\\s*${NUM})?`;
const DOSE = new RegExp(
  `${RANGE}\\s*(?:مليلتر|ملليلتر|ملل|مل|سم³|سم3|سم مكعب|غرام(?:ات|اً)?|جرام(?:ات|اً)?|غم|جم|غ|كغم|كغ|millilit(?:er|re)s?|ml|cc|grams?|kg|g)` +
  '(?![\\p{L}])[^\\n.،؛;,()\\d]{0,25}?(?:\\/|لكل|في كل|في|per|in|to|على)\\s*' +
  `(?:${RANGE}\\s*)?(?:لترات|لتر|ليتر|دونم|هكتار|lit(?:er|re)s?|l|dunams?|hectares?)(?![\\p{L}])` +
  '(?:\\s*(?:من الماء|ماء|of water|water))?', 'giu');

// "كل 7-10 أيام", "كل أسبوعين", "every 10 days"
const EVERY = new RegExp(
  `(?:كل|بعد|every|after)\\s+(?:(?:${RANGE}\\s*)?(?:أيام|يوماً|يومًا|يوم|أسابيع|أسبوع|days?|weeks?)|أسبوعين|يومين)(?![\\p{L}])`, 'giu');
const CHEMICAL = /مبيد|pesticide|fungicide|insecticide|miticide/i;

function withoutDoses(text, lang, items) {
  const [dose, often] = lang === 'en'
    ? ['the dose on the label', 'as often as the label says']
    : ['الجرعة المكتوبة على العبوة', 'حسب الفترة المكتوبة على العبوة'];
  const treatments = items.filter((p) => p.kinds?.includes('treatments')).flatMap(namesOf);
  return text.replace(DOSE, dose)
    // One numbered step (with its own bullets) or paragraph at a time.
    .split(/(\n(?=\s{0,1}\d+[.)]|\s*\n|\*\*))/)
    .map((part) => {
      const p = ` ${plain(part)} `;
      const chemical = CHEMICAL.test(part) || treatments.some((n) => p.includes(` ${n} `));
      return chemical ? part.replace(EVERY, often) : part;
    }).join('');
}

const SAFE = /آمن|امن|غير سام|لا تضر|\bsafe\b|non-?toxic|pet-?friendly/i;
const NOT_SAFE = /غير (?:ال)?آمن|ليست? آمن|ليسا آمن|not (?:pet-?)?safe|unsafe|isn't safe|aren't safe/i;

function withPetWarning(text, lang, shown, items) {
  const harmful = items.filter(harmsPets);
  const named = (words, p) => namesOf(p).some((n) => words.includes(` ${n} `) || words.includes(` ال${n} `));
  const toxic = new Set(shown.filter(harmsPets));
  let wrong = false;
  const kept = text.split('\n').map((line) => line
    .split(/(?<=[.!؟?])\s+/)
    .filter((part) => {
      const claim = PETS.test(part) && SAFE.test(part) && !NOT_SAFE.test(part);
      // A line about another plant only ("السبايدر آمن للقطط") may stay.
      if (!claim) return true;
      const words = ` ${plain(part)} `;
      const here = harmful.filter((p) => named(words, p));
      const fine = !here.length &&
        (!toxic.size || items.some((p) => safeForPets(p) && named(words, p)));
      if (fine) return true;
      here.forEach((p) => toxic.add(p));
      wrong = true;
      return false;
    }).join(' '))
    // Nothing left of a list line but its number or dash.
    .filter((line) => !/^\s*(?:\d+[.)]|[-*•])\s*$/.test(line)).join('\n').trim();
  if (!wrong) return text;
  const names = [...toxic].map((p) => shortName(p, lang));
  return kept + (lang === 'en'
    ? `\n\nNote: not safe for cats and dogs, keep out of their reach: ${names.join(', ')}.`
    : `\n\nانتبه: غير آمن للقطط والكلاب، فأبعده عن متناولها: ${names.join('، ')}.`);
}

/** Takes the "PRODUCTS: ..." line off the reply; returns the ids to show. */
function pickProducts(reply, items, lang = 'ar') {
  const m = reply.match(/\n?[ \t*_]*PRODUCTS:\s*([^\n]*)\s*$/i);
  const text = (m ? reply.slice(0, m.index) : reply).trim()
    // Our own notes in the list ("[fungus,rot]") are not for the reader.
    .replace(/\s*[[(](?:(?:fungus|rot|pests|bacteria|nutrients|sun|water|lowLight|pet-safe|toxic-to-pets)[,\s]*)+[\])]/g, '')
    .replace(/["“”«»]?toxic[-‑ ]to[-‑ ]pets["“”«»]?/gi,
      lang === 'en' ? 'harmful to pets' : 'ضارّ بالحيوانات الأليفة')
    .replace(/["“”«»]?pet[-‑]safe["“”«»]?/gi,
      lang === 'en' ? 'safe for pets' : 'آمن للحيوانات الأليفة');
  const listed = m
    ? m[1].split(/[;؛,،]/).map((n) => plain(n.replace(/[[(].*?[\])]/g, ' '))).filter(Boolean)
    : [];
  const ids = mentioned(text, listed, items);
  const shown = ids.map((id) => items.find((p) => p.id === id));
  return { text: withPetWarning(withoutDoses(text, lang, items), lang, shown, items), ids };
}

module.exports = { loadCatalog, catalogBrief, pickProducts };
