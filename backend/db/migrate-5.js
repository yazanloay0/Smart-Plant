// Real catalog, step 1: Arabic product names, archiving old products
// (they leave the store but stay on old bills), and the new kinds
// (rare plants, fruit trees, seeds, farm tools). Safe to run more than once.
//
//   node db/migrate-5.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  'ALTER TABLE products ADD COLUMN IF NOT EXISTS name_ar TEXT',
  'ALTER TABLE products ADD COLUMN IF NOT EXISTS archived BOOLEAN NOT NULL DEFAULT false',
  // The company's logo (an uploaded photo), shown next to its products.
  'ALTER TABLE companies ADD COLUMN IF NOT EXISTS logo_url TEXT',
  `DO $$ DECLARE c text; BEGIN
     SELECT conname INTO c FROM pg_constraint
     WHERE conrelid = 'product_categories'::regclass AND contype = 'c';
     IF c IS NOT NULL THEN EXECUTE format('ALTER TABLE product_categories DROP CONSTRAINT %I', c); END IF;
   END $$`,
  `ALTER TABLE product_categories ADD CONSTRAINT product_categories_category_check
     CHECK (category IN ('indoor', 'lowLight', 'petFriendly', 'airPurifying',
                         'succulents', 'outdoor', 'ceramics', 'treatments',
                         'rare', 'trees', 'seeds', 'tools', 'fertilizers'))`,
];

(async () => {
  for (const sql of steps) await db.query(sql);
  console.log('Products: name_ar and archived added; new kinds allowed.');
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
