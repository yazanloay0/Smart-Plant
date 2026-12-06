// Lets the AI chats (the plant doctor and the "Ask" assistant) suggest real
// products from our store: a gift, a plant for a dark corner, seeds for
// the season, a treatment for a disease...
//
//   const { loadCatalog, catalogBrief, pickProducts } = require('./ai_products');
//   const items = await loadCatalog();
//   system prompt += catalogBrief(items)
//   const { text, ids } = pickProducts(reply, items);
//
// The model ends its answer with "PRODUCTS: id1,id2"; pickProducts takes
// that line off and keeps only ids we really sell.

const db = require('../db');

/** Everything on sale now (approved, not archived, in stock). */
async function loadCatalog() {
  const { rows } = await db.query(
    `SELECT p.id, COALESCE(NULLIF(p.name_ar, ''), p.name) AS name, p.price, p.treats,
            p.pet_safe, p.difficulty, c.name AS company,
            COALESCE(array_agg(pc.category) FILTER (WHERE pc.category IS NOT NULL), '{}') AS kinds,
            left(COALESCE(NULLIF(p.description_ar, ''), p.description_en, ''), 110) AS about
     FROM products p
     LEFT JOIN companies c ON c.id = p.company_id
     LEFT JOIN product_categories pc ON pc.product_id = p.id
     WHERE p.approved AND NOT p.archived AND p.stock > 0
     GROUP BY p.id, c.name
     ORDER BY p.price`);
  return rows;
}

/** The store list for the system prompt, and how to recommend from it. */
function catalogBrief(items) {
  if (!items.length) return '';
  const lines = items.map((p) => [
    p.id,
    p.name,
    p.kinds.join('/'),
    p.treats.length ? `treats ${p.treats.join('/')}` : '',
    p.pet_safe ? 'pet-safe' : '',
    `${Number(p.price)} ILS`,
    p.company || '',
    p.about.replace(/\s+/g, ' '),
  ].filter(Boolean).join(' | '));
  return 'Our SmartPlant store sells these products ' +
    '(id | name | kinds | treats | price | company | about):\n' + lines.join('\n') + '\n\n' +
    'Whenever a product would help - the user wants a gift, asks what to buy or ' +
    'plant, wants a plant for a place (balcony, dark room, office, with pets), ' +
    'needs seeds, a pot, a tool, a fertiliser, or a treatment for a disease or ' +
    'pest - suggest 1 to 4 products FROM THIS LIST that fit (and the budget if ' +
    'given), by their exact name, say why each fits, and say they are in the ' +
    'SmartPlant store. For treatments say to follow the dose on the label (do ' +
    'not make up doses). Never write the ids in the answer, never make up ' +
    'products, and prefer ours over other brands. If no product is needed, ' +
    'suggest none. Then, on the very last line and nothing after it, write ' +
    'exactly "PRODUCTS: " followed by the ids you suggested, separated by ' +
    'commas (or "PRODUCTS: none").';
}

/** Takes the "PRODUCTS: ..." line off the reply; returns the known ids. */
function pickProducts(reply, items) {
  const known = new Set(items.map((p) => p.id));
  const m = reply.match(/\n?[ \t*_]*PRODUCTS:\s*([^\n]*)\s*$/i);
  let text = m ? reply.slice(0, m.index).trim() : reply;
  const ids = m
    ? m[1].split(/[,\s]+/).map((s) => s.replace(/[^\w-]/g, ''))
      .filter((id, i, all) => known.has(id) && all.indexOf(id) === i).slice(0, 4)
    : [];
  // The model sometimes writes an id next to the name ("(confidor-350)").
  for (const id of known) {
    const esc = id.replace(/[-]/g, '\\-');
    text = text.replace(new RegExp(`\\s*[(\\[\`]\\s*${esc}\\s*[)\\]\`]`, 'gi'), '');
  }
  return { text, ids };
}

module.exports = { loadCatalog, catalogBrief, pickProducts };
