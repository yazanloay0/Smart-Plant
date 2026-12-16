// Photo check-ups, and treatments: a "treatments" category, what each product treats, and the
// sample treatment products the plant doctor can suggest. Keeps every row;
// safe to run more than once.
//
//   node db/migrate-3.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const fs = require('fs');
const path = require('path');
const db = require('./index');

const steps = [
  // Photo check-ups saved to a plant.
  `CREATE TABLE IF NOT EXISTS plant_checkups (
     id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     plant_id   BIGINT      NOT NULL REFERENCES garden_plants (id) ON DELETE CASCADE,
     image_path TEXT,
     healthy    BOOLEAN,
     confidence REAL,
     summary    TEXT        NOT NULL,
     diseases   JSONB       NOT NULL DEFAULT '[]',
     created_at TIMESTAMPTZ NOT NULL DEFAULT now()
   )`,
  'CREATE INDEX IF NOT EXISTS plant_checkups_plant_idx ON plant_checkups (plant_id, created_at)',
  // What a product treats: fungus, pests, bacteria, rot, nutrients, water, sun.
  "ALTER TABLE products ADD COLUMN IF NOT EXISTS treats TEXT[] NOT NULL DEFAULT '{}'",
  // Allow the new category.
  `DO $$ DECLARE c text; BEGIN
     SELECT conname INTO c FROM pg_constraint
     WHERE conrelid = 'product_categories'::regclass AND contype = 'c';
     IF c IS NOT NULL THEN EXECUTE format('ALTER TABLE product_categories DROP CONSTRAINT %I', c); END IF;
   END $$`,
  `ALTER TABLE product_categories ADD CONSTRAINT product_categories_category_check
     CHECK (category IN ('indoor', 'lowLight', 'petFriendly', 'airPurifying',
                         'succulents', 'outdoor', 'ceramics', 'treatments'))`,
];

(async () => {
  for (const sql of steps) await db.query(sql);
  await db.query(fs.readFileSync(path.join(__dirname, 'seed-treatments.sql'), 'utf8'));
  const { rows } = await db.query(
    "SELECT id, name, treats FROM products WHERE cardinality(treats) > 0 ORDER BY id");
  console.log('Treatment products:');
  for (const r of rows) console.log(`  ${r.id.padEnd(22)} ${r.name.padEnd(28)} ${r.treats.join(', ')}`);
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
