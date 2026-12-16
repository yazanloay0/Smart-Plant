// Updates a database built from an older schema.sql to the current one,
// keeping every row. Safe to run more than once.
//
//   node db/migrate-2.js
//
// (A database built from the current schema.sql already has all of this.)

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  // Profile, settings and read notifications live with the user.
  'ALTER TABLE users ADD COLUMN IF NOT EXISTS city TEXT',
  "ALTER TABLE users ADD COLUMN IF NOT EXISTS settings JSONB NOT NULL DEFAULT '{}'",
  "ALTER TABLE users ADD COLUMN IF NOT EXISTS read_notifications TEXT[] NOT NULL DEFAULT '{}'",

  // Garden: light can be unknown, and watering keeps the time of day.
  'ALTER TABLE garden_plants ALTER COLUMN light DROP NOT NULL',
  'ALTER TABLE garden_plants ALTER COLUMN light DROP DEFAULT',
  `DO $$ BEGIN
     IF (SELECT data_type FROM information_schema.columns
         WHERE table_name = 'garden_plants' AND column_name = 'last_watered') = 'date' THEN
       ALTER TABLE garden_plants ALTER COLUMN last_watered TYPE TIMESTAMPTZ
         USING last_watered::timestamptz;
     END IF;
   END $$`,

  // Cart, kept on the server so it follows the account.
  `CREATE TABLE IF NOT EXISTS cart_items (
     user_id    BIGINT  NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     product_id TEXT    NOT NULL REFERENCES products (id) ON DELETE CASCADE,
     quantity   INTEGER NOT NULL CHECK (quantity > 0),
     PRIMARY KEY (user_id, product_id)
   )`,

  // Visits: where exactly, for the engineer's map.
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS label TEXT',
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS lat DOUBLE PRECISION',
  'ALTER TABLE visits ADD COLUMN IF NOT EXISTS lng DOUBLE PRECISION',
];

(async () => {
  for (const sql of steps) await db.query(sql);
  // Sample garden history, engineer reviews, visits and chats (skips rows
  // that are already there).
  const extra = require('fs').readFileSync(require('path').join(__dirname, 'seed-extra.sql'), 'utf8');
  await db.query(extra);
  console.log(`Database is up to date (${steps.length} steps checked).`);
  await db.pool.end();
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
