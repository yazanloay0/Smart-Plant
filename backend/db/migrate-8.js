// Messages with companies, and the engineer's photo:
//  - a chat thread is now with an engineer OR a company (customers message
//    companies from inside the app instead of calling them),
//  - engineers get a profile photo they set from their dashboard.
// Safe to run more than once.
//
//   node db/migrate-8.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  'ALTER TABLE chat_threads ALTER COLUMN expert_id DROP NOT NULL',
  'ALTER TABLE chat_threads ADD COLUMN IF NOT EXISTS company_id BIGINT REFERENCES companies (id) ON DELETE CASCADE',
  `DO $$ BEGIN
     IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chat_threads_one_side') THEN
       ALTER TABLE chat_threads ADD CONSTRAINT chat_threads_one_side
         CHECK ((expert_id IS NULL) <> (company_id IS NULL));
     END IF;
   END $$`,
  'CREATE UNIQUE INDEX IF NOT EXISTS chat_threads_company_other ON chat_threads (company_id, other_id) WHERE company_id IS NOT NULL',
  'ALTER TABLE experts ADD COLUMN IF NOT EXISTS photo_url TEXT',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-8: company chats and engineer photos ready.');
  } catch (e) {
    console.error('migrate-8 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
