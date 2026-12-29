require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

const IDS = ['herb-naana', 'grape-dabouki', 'apricot-mestkawi', 'fig-khdari',
  'fig-swadi', 'fig-mwazi', 'lemon-baladi', 'apple'];

(async () => {
  const c = await db.pool.connect();
  try {
    await c.query('BEGIN');
    const marks = await c.query(
      'UPDATE products SET pet_safe = false WHERE id = ANY($1) AND pet_safe IS DISTINCT FROM false', [IDS]);
    const kinds = await c.query(
      "DELETE FROM product_categories WHERE product_id = ANY($1) AND category = 'petFriendly'", [IDS]);
    await c.query('COMMIT');
    console.log(`migrate-17-pet-safety: ${marks.rowCount} products marked not safe for pets, ` +
      `${kinds.rowCount} taken out of "Pet friendly".`);
  } catch (e) {
    await c.query('ROLLBACK').catch(() => {});
    console.error('migrate-17-pet-safety failed:', e.message);
    process.exitCode = 1;
  } finally {
    c.release();
    await db.pool.end();
  }
})();
