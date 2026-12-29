require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const db = require('./index');

(async () => {
  const c = await db.pool.connect();
  try {
    await c.query('BEGIN');
    const titles = [
      ['خصم ₪20 على أول طلب إلك فوق ₪100', 'خصم ₪20 على أول طلب لك فوق ₪100'],
      ['خصم 10% بموسم قطف الزيتون', 'خصم 10% في موسم قطف الزيتون'],
      ['خصم 15% على الطلب فوق ₪250', 'خصم 15% على الطلبات فوق ₪250'],
    ];
    let offers = 0;
    for (const [from, to] of titles) {
      offers += (await c.query('UPDATE coupons SET title_ar = $2 WHERE title_ar = $1', [from, to])).rowCount;
    }
    const { rows } = await c.query(
      `UPDATE products SET
         description_ar = 'شجرة زيتون للحديقة أو لأصيص كبير في مكان مشمس. تتحمّل العطش، ويكفيها ريّ معتدل.',
         description_en = 'Olive tree for the garden, or a large pot in full sun. Handles drought; water it moderately.'
       WHERE name = 'زيتون' AND description_ar = 'اشجار زيتون' RETURNING id`);
    for (const { id } of rows) {
      await c.query("DELETE FROM product_categories WHERE product_id = $1 AND category = 'indoor'", [id]);
      await c.query(
        `INSERT INTO product_categories (product_id, category)
         VALUES ($1, 'outdoor'), ($1, 'trees') ON CONFLICT DO NOTHING`, [id]);
    }
    await c.query('COMMIT');
    console.log(`migrate-16-offer-wording: ${offers} offer titles, ${rows.length} olive product.`);
  } catch (e) {
    await c.query('ROLLBACK').catch(() => {});
    console.error('migrate-16-offer-wording failed:', e.message);
    process.exitCode = 1;
  } finally {
    c.release();
    await db.pool.end();
  }
})();
