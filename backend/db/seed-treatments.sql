-- Treatment products for the plant doctor. Each says what it treats
-- (products.treats); the doctor matches those to the diagnosis.
-- Products without a photo yet use an "icon:" image, which the app draws as
-- an icon; the admin or company can add a real photo later.
-- Skips products that already exist.

INSERT INTO products (id, company_id, name, description_en, description_ar, image_asset,
                      price, badge_label, stock, treats)
SELECT t.id, c.id, t.name, t.en, t.ar, t.img, t.price, t.badge, t.stock, t.treats::text[]
FROM companies c
JOIN (VALUES
  ('copper-fungicide', 'Copper Fungicide Spray',
   'Copper spray against fungal and bacterial leaf spots, blight and downy mildew. Spray both sides of the leaves every 7 to 10 days.',
   'بخاخ نحاس ضد بقع الأوراق الفطرية والبكتيرية واللفحة والبياض الزغبي. رش الورقة من الوجهين كل 7 لـ 10 أيام.',
   'icon:spray', 18.00, 'Fungus', 25, '{fungus,bacteria}'),
  ('sulfur-powder', 'Garden Sulfur Powder',
   'Fine sulfur for powdery mildew and rust on vegetables, roses and vines. Dust lightly in the cool of the day.',
   'كبريت ناعم للبياض الدقيقي والصدأ على الخضار والورد والعنب. رشّه خفيف وقت البرودة.',
   'icon:powder', 9.50, 'Mildew', 30, '{fungus}'),
  ('insecticidal-soap', 'Insecticidal Soap',
   'Potassium soap that kills aphids, whitefly, mealybugs and spider mites on contact. Safe on herbs once rinsed.',
   'صابون بوتاسي بيقتل المن والذبابة البيضا والبق الدقيقي والعنكبوت الأحمر باللمس. آمن على الأعشاب بعد الغسيل.',
   'icon:spray', 12.00, 'Pests', 30, '{pests}'),
  ('sticky-traps', 'Yellow Sticky Traps (10)',
   'Catch fungus gnats, whitefly and aphids around indoor plants. Hang one per pot near the soil.',
   'بتصيد ذبابة الفطر والذبابة البيضا والمن حوالين النباتات الداخلية. علّق وحدة لكل أصيص قريب من التربة.',
   'icon:trap', 6.00, 'Pests', 40, '{pests}'),
  ('liquid-fertilizer', 'Balanced Liquid Fertilizer',
   'NPK 7-7-7 with trace elements for pale or yellowing leaves and slow growth. One capful in 1 litre every two weeks.',
   'سماد سائل متوازن 7-7-7 مع عناصر صغرى للأوراق الباهتة أو المصفرّة والنمو البطيء. غطا واحد لكل لتر كل أسبوعين.',
   'icon:bottle', 11.00, 'Feed', 35, '{nutrients}'),
  ('iron-chelate', 'Iron Chelate',
   'Fixes yellow leaves with green veins (iron chlorosis), common in our chalky soil. Water in once a month.',
   'بيعالج اصفرار الأوراق مع بقاء العروق خضرا (نقص الحديد)، منتشر بتربتنا الكلسية. اسقيه مرة بالشهر.',
   'icon:bottle', 8.50, 'Feed', 25, '{nutrients}'),
  ('root-rescue', 'Root Rot Rescue Kit',
   'Peroxide rinse and fresh airy mix for roots that went soft and brown from too much water. Includes a how-to card.',
   'محلول بيروكسيد وخلطة تربة جديدة متهوية للجذور اللي صارت طرية وبنية من كثرة المي. معه كرت خطوات.',
   'icon:kit', 15.00, 'Root rot', 15, '{rot,fungus}')
) AS t(id, name, en, ar, img, price, badge, stock, treats) ON c.name = 'Plant Care Essentials'
ON CONFLICT (id) DO NOTHING;

-- The neem spray we already sell treats pests and some fungus.
UPDATE products SET treats = '{pests,fungus}'
WHERE id = 'neem-spray' AND cardinality(treats) = 0;

INSERT INTO product_categories (product_id, category)
SELECT id, 'treatments' FROM products WHERE cardinality(treats) > 0
ON CONFLICT DO NOTHING;
