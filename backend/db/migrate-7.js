// Likes and comments on posts: anyone signed in can like a post (once) and
// comment on it. Safe to run more than once.
//
//   node db/migrate-7.js

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const steps = [
  `CREATE TABLE IF NOT EXISTS post_likes (
     post_id    BIGINT      NOT NULL REFERENCES posts (id) ON DELETE CASCADE,
     user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
     PRIMARY KEY (post_id, user_id)
   )`,
  `CREATE TABLE IF NOT EXISTS post_comments (
     id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     post_id    BIGINT      NOT NULL REFERENCES posts (id) ON DELETE CASCADE,
     user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
     body       TEXT        NOT NULL,
     created_at TIMESTAMPTZ NOT NULL DEFAULT now()
   )`,
  'CREATE INDEX IF NOT EXISTS post_comments_post_idx ON post_comments (post_id, created_at)',
];

(async () => {
  try {
    for (const sql of steps) await db.query(sql);
    console.log('migrate-7: post likes and comments ready.');
  } catch (e) {
    console.error('migrate-7 failed:', e.message);
    process.exitCode = 1;
  } finally {
    await db.pool.end();
  }
})();
