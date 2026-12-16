-- SmartPlant sample data. Built from the app's demo data, so the app
-- and the database start out the same. Run it after schema.sql.
--
-- Demo passwords (hashed below with bcrypt):
--   admins   ahmad@ / yazan@smartplant.com      Admin@123
--   engineer engineer@smartplant.com            Engineer@123
--   couriers baraa@ / mohammad@smartplant.com   Delivery@123
--   companies greenroots@ / ceramics@ / olive@  Vendor@123
--   customer elena.rossi@botanica.io            BotanicaBloom2024

BEGIN;

-- Users
INSERT INTO users (role, full_name, full_name_ar, email, password_hash, phone) VALUES
  ('admin', 'Ahmad Al-Jabi', 'أحمد الجابي', 'ahmad@smartplant.com', '$2a$10$/JaFWr7uuAYQOc.3lSigcOklj4GohRaN94SKchT7GR6Vbd.KAAvMC', NULL),
  ('admin', 'Yazan Fallah', 'يزن فلاح', 'yazan@smartplant.com', '$2a$10$/JaFWr7uuAYQOc.3lSigcOklj4GohRaN94SKchT7GR6Vbd.KAAvMC', NULL),
  ('expert', 'Eng. Mahmoud Yaseen', 'م. محمود ياسين', 'engineer@smartplant.com', '$2a$10$4sKTUewtCkAVLu00aDgOleUnH5rMEDr6f/3igeUSZOWYxYuzGzpiu', NULL),
  ('courier', 'Baraa Abu Halimeh', 'براء أبو حليمة', 'baraa@smartplant.com', '$2a$10$xLsKbqraZVTj.e9sb33Q6ODkLTz5NSX1EjMGt/hBWyCkcOmevwiPC', '+970 59 555 1010'),
  ('courier', 'Mohammad Dawabsheh', 'محمد دوابشة', 'mohammad@smartplant.com', '$2a$10$xLsKbqraZVTj.e9sb33Q6ODkLTz5NSX1EjMGt/hBWyCkcOmevwiPC', '+970 59 555 2020'),
  ('vendor', 'Samer Odeh', NULL, 'greenroots@smartplant.com', '$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2', '+970 9 238 4411'),
  ('vendor', 'Rania Tamimi', NULL, 'ceramics@smartplant.com', '$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2', '+970 2 222 7788'),
  ('vendor', 'Khaled Jarrar', NULL, 'olive@smartplant.com', '$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2', '+970 4 250 3399'),
  ('customer', 'Elena Haddad', NULL, 'elena.rossi@botanica.io', '$2a$10$n.0GBcbvf2hztcZOuuxBi.iMMgSihT2Z4wyQqdMbkAy6PCv2buvFm', '+970 59 123 4567'),
  ('customer', 'Omar Khaled', NULL, 'omar.khaled@example.com', NULL, NULL),
  ('customer', 'Rana Yousef', NULL, 'rana.yousef@example.com', NULL, NULL),
  ('customer', 'Khalil Odeh', NULL, 'khalil.odeh@example.com', NULL, NULL),
  ('customer', 'Lina Saleh', NULL, 'lina.saleh@example.com', NULL, NULL),
  ('customer', 'Adam Nasser', NULL, 'adam.nasser@example.com', NULL, NULL),
  ('customer', 'Huda Ali', NULL, 'huda.ali@example.com', NULL, NULL),
  ('customer', 'Sami Hamdan', NULL, 'sami.hamdan@example.com', NULL, NULL);

-- Companies (the last four supply the store but have no dashboard yet)
INSERT INTO companies (name, city, phone, contact_name, user_id, approved) VALUES
  ('GreenRoots Nursery', 'Nablus', '+970 9 238 4411', 'Samer Odeh', (SELECT id FROM users WHERE email = 'greenroots@smartplant.com'), true),
  ('Studio Ceramics', 'Hebron', '+970 2 222 7788', 'Rania Tamimi', (SELECT id FROM users WHERE email = 'ceramics@smartplant.com'), true),
  ('Jenin Olive Nursery', 'Jenin', '+970 4 250 3399', 'Khaled Jarrar', (SELECT id FROM users WHERE email = 'olive@smartplant.com'), true),
  ('Urban Jungle Co.', 'Ramallah', NULL, NULL, NULL, true),
  ('Flora Botanics', 'Ramallah', NULL, NULL, NULL, true),
  ('Desert Bloom Co.', 'Jericho', NULL, NULL, NULL, true),
  ('Plant Care Essentials', 'Nablus', NULL, NULL, NULL, true);

-- Products
INSERT INTO products (id, company_id, name, description_en, description_ar, image_asset,
                      price, old_price, badge_label, stock, light, water_every_days,
                      difficulty, pet_safe) VALUES
  ('monstera', (SELECT id FROM companies WHERE name = 'GreenRoots Nursery'), 'Monstera Deliciosa',
   'The classic split-leaf plant. Fast growing and forgiving, it brings a jungle feel to any bright corner.',
   'نبتة الأوراق المشقوقة الكلاسيكية. سريعة النمو وسهلة العناية، وبتعطي أي زاوية مضيئة إحساس الغابة.',
   'assets/images/store_monstera.jpg', 34.0, 42.0, 'Best Seller', 20, 'indirect', 7, 'easy', false),
  ('zz-plant', (SELECT id FROM companies WHERE name = 'Urban Jungle Co.'), 'ZZ Plant',
   'Glossy leaves that shrug off low light and missed waterings. Perfect for offices and first-time plant parents.',
   'أوراق لامعة بتتحمل الضوء الخفيف ونسيان السقاية. مثالية للمكاتب ولأول نبتة إلك.',
   'assets/images/store_zz_plant.jpg', 28.0, NULL, 'Low Light', 4, 'low', 14, 'easy', false),
  ('bird-of-paradise', (SELECT id FROM companies WHERE name = 'Flora Botanics'), 'Bird of Paradise',
   'Tall, paddle-shaped leaves that make a bold statement. Loves sun and a little humidity.',
   'أوراق طويلة على شكل مجداف بتلفت النظر. بتحب الشمس وشوية رطوبة.',
   'assets/images/store_bird_of_paradise.jpg', 58.0, NULL, 'Statement', 20, 'bright', 7, 'moderate', false),
  ('peace-lily', (SELECT id FROM companies WHERE name = 'GreenRoots Nursery'), 'Peace Lily',
   'White blooms and deep green leaves. It droops when thirsty, so it tells you exactly when to water.',
   'زهور بيضاء وأوراق خضراء غامقة. بتميل لما تعطش، فبتحكيلك بالضبط إمتى تسقيها.',
   'assets/images/store_peace_lily.jpg', 24.0, NULL, 'Air Purifying', 20, 'medium', 5, 'easy', false),
  ('snake-plant', (SELECT id FROM companies WHERE name = 'Urban Jungle Co.'), 'Snake Plant',
   'Upright, sword-like leaves that clean the air and survive almost anything.',
   'أوراق منتصبة زي السيوف بتنقي الهوا وبتتحمل تقريباً كل إشي.',
   'assets/images/snake_plant_laurentii.jpg', 26.0, NULL, 'Easy Care', 20, 'low', 14, 'easy', false),
  ('cactus', (SELECT id FROM companies WHERE name = 'Desert Bloom Co.'), 'Barrel Cactus',
   'A round, golden-spined cactus for the sunniest windowsill. Water rarely.',
   'صبار دائري بأشواك ذهبية لأكثر شباك مشمس. اسقيه نادراً.',
   'assets/images/store_cactus.jpg', 18.0, NULL, 'Low Water', 20, 'bright', 21, 'easy', true),
  ('succulent', (SELECT id FROM companies WHERE name = 'Studio Ceramics'), 'Echeveria Succulent',
   'A rosette of soft blue-green leaves in a hand-made pot. Small, neat and safe around pets.',
   'وردة من أوراق خضراء مزرقة بأصيص مصنوع يدوياً. صغيرة ومرتبة وآمنة للحيوانات.',
   'assets/images/store_succulent.jpg', 16.0, NULL, 'Compact', 20, 'bright', 12, 'easy', true),
  ('fiddle-leaf-fig', (SELECT id FROM companies WHERE name = 'Flora Botanics'), 'Fiddle Leaf Fig',
   'Large violin-shaped leaves on a slim trunk. Give it steady light and keep it away from drafts.',
   'أوراق كبيرة على شكل كمان فوق ساق رفيعة. أعطيها ضوء ثابت وبعّدها عن تيارات الهوا.',
   'assets/images/fiddle_leaf_fig.jpg', 45.0, NULL, 'Bright Light', 20, 'bright', 7, 'moderate', false),
  ('calathea-orbifolia', (SELECT id FROM companies WHERE name = 'GreenRoots Nursery'), 'Calathea Orbifolia',
   'Round, silver-striped leaves that fold up at night. Likes humid air and soft, filtered light.',
   'أوراق دائرية بخطوط فضية بتنطوي بالليل. بتحب الهوا الرطب والضوء الناعم.',
   'assets/images/calathea_orbifolia.jpg', 32.0, NULL, 'Pet Friendly', 20, 'indirect', 4, 'expert', true),
  ('olive-tree', (SELECT id FROM companies WHERE name = 'Jenin Olive Nursery'), 'Olive Tree',
   'A young Nabali olive tree, the pride of Palestinian hills. Hardy, drought tolerant and happy in a big pot on a sunny balcony.',
   'شجرة زيتون نبالي صغيرة، فخر جبال فلسطين. قوية وبتتحمل العطش، وبتعيش مبسوطة بأصيص كبير على بلكونة مشمسة.',
   'assets/images/olive_2.jpg', 68.0, NULL, 'Patio Ready', 3, 'bright', 10, 'easy', true),
  ('neem-spray', (SELECT id FROM companies WHERE name = 'Plant Care Essentials'), 'Organic Neem Spray',
   'Cold-pressed neem oil spray. Treats leaf spots, mildew and common pests without harsh chemicals.',
   'بخاخ زيت النيم المعصور على البارد. بيعالج بقع الأوراق والبياض والحشرات الشائعة بدون كيماويات قاسية.',
   'icon:spray', 14.5, NULL, 'Organic', 20, NULL, NULL, NULL, NULL),
  ('nordic-pot', (SELECT id FROM companies WHERE name = 'Studio Ceramics'), 'Nordic Pot (8")',
   'Hand-thrown ceramic pot with a drainage hole and saucer. Fits plants up to 20 cm wide.',
   'أصيص فخار مصنوع يدوياً مع فتحة تصريف وصحن. بيناسب نباتات لحد 20 سم عرض.',
   'assets/images/store_nordic_pot.jpg', 22.0, NULL, 'Artisan', 20, NULL, NULL, NULL, NULL);

INSERT INTO product_categories (product_id, category) VALUES
  ('monstera', 'indoor'),
  ('zz-plant', 'indoor'),
  ('zz-plant', 'lowLight'),
  ('bird-of-paradise', 'indoor'),
  ('bird-of-paradise', 'outdoor'),
  ('peace-lily', 'indoor'),
  ('peace-lily', 'lowLight'),
  ('peace-lily', 'airPurifying'),
  ('snake-plant', 'indoor'),
  ('snake-plant', 'lowLight'),
  ('snake-plant', 'airPurifying'),
  ('cactus', 'indoor'),
  ('cactus', 'succulents'),
  ('succulent', 'indoor'),
  ('succulent', 'succulents'),
  ('succulent', 'petFriendly'),
  ('fiddle-leaf-fig', 'indoor'),
  ('calathea-orbifolia', 'indoor'),
  ('calathea-orbifolia', 'petFriendly'),
  ('olive-tree', 'outdoor'),
  ('nordic-pot', 'ceramics');

-- Product reviews (the same ones the app shows)
INSERT INTO product_reviews (product_id, user_id, stars, body, created_at, reply_body, replied_at) VALUES
  ('monstera', (SELECT id FROM users WHERE full_name = 'Omar Khaled'), 5, 'وصلت مغلفة منيح وأكبر من الصورة. بعد شهر طلعت ورقة جديدة.', now() - interval '12 days', 'يسعدنا هالكلام! انتبه تسقيها بس لما يجف أول 3 سم من التربة.', now() - interval '11 days'),
  ('monstera', (SELECT id FROM users WHERE full_name = 'Rana Yousef'), 4, 'نبتة حلوة وصحية، بس التوصيل تأخر يوم.', now() - interval '20 days', NULL, NULL),
  ('monstera', (SELECT id FROM users WHERE full_name = 'Khalil Odeh'), 5, 'ثاني مرة بشتري منهم، دايماً النباتات بحالة ممتازة.', now() - interval '41 days', NULL, NULL),
  ('olive-tree', (SELECT id FROM users WHERE full_name = 'Lina Saleh'), 5, 'زيتونة نبالي صحية، حطيتها بالبلكونة وماشية تمام.', now() - interval '30 days', NULL, NULL),
  ('peace-lily', (SELECT id FROM users WHERE full_name = 'Adam Nasser'), 4, 'حلوة، بس الأصيص البلاستيك صغير شوي عليها.', now() - interval '8 days', NULL, NULL),
  ('peace-lily', (SELECT id FROM users WHERE full_name = 'Huda Ali'), 2, 'وصلت وفي ورقتين صفر. إن شاء الله تتحسن.', now() - interval '3 days', NULL, NULL),
  ('nordic-pot', (SELECT id FROM users WHERE full_name = 'Sami Hamdan'), 5, 'الفخار ثقيل ومتين، ولونه أحلى من الصورة.', now() - interval '15 days', NULL, NULL);

-- Coupons
-- Offers apply on their own at checkout (the best one the order qualifies for).
INSERT INTO coupons (code, title_en, title_ar, percent, amount, min_subtotal, starts_at, expires_at, first_order_only) VALUES
  ('OLIVE10', '10% off during the olive harvest', 'خصم 10% بموسم قطف الزيتون', 10, NULL, 0, '2026-10-01', '2026-11-30', false),
  ('WELCOME5', '$5 off your first order over $30', '5$ خصم على أول طلب إلك فوق 30$', NULL, 5, 30, '2026-01-01', '2027-03-31', true),
  ('BALCONY15', '15% off orders over $60', 'خصم 15% على الطلب فوق 60$', 15, NULL, 60, '2026-11-01', '2027-01-15', false);

-- Couriers and the cities they cover
INSERT INTO couriers (user_id, vehicle_en, vehicle_ar, zone_name_en, zone_name_ar) VALUES
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Motorbike', 'دراجة نارية', 'Nablus and the north', 'نابلس والشمال'),
  ((SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), 'Delivery van', 'فان توصيل', 'Ramallah and the south', 'رام الله والجنوب');
INSERT INTO courier_cities (courier_id, city) VALUES
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Nablus'),
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Asira ash-Shamaliya'),
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Tubas'),
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Jenin'),
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Tulkarm'),
  ((SELECT id FROM users WHERE email = 'baraa@smartplant.com'), 'Qalqilya'),
  ((SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), 'Ramallah'),
  ((SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), 'Bethlehem'),
  ((SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), 'Hebron');

-- The engineer
INSERT INTO experts (user_id, specialty, city_en, city_ar, years_experience, bio_en, bio_ar, approved) VALUES
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'agronomist', 'Asira ash-Shamaliya', 'عصيرة الشمالية', 10,
   'Agricultural engineer from Asira ash-Shamaliya. Plant diseases and pests, soil and fertilising, olive and fruit trees, irrigation and home gardens.',
   'مهندس زراعي من عصيرة الشمالية. أمراض النبات والآفات، التربة والتسميد، أشجار الزيتون والأشجار المثمرة، الري والحدائق المنزلية.',
   true);
INSERT INTO expert_services (expert_id, service_en, service_ar) VALUES
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'Plant disease diagnosis', 'تشخيص أمراض النبات'),
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'Soil and fertiliser plan', 'التربة وخطة التسميد'),
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'Olive and fruit trees', 'الزيتون والأشجار المثمرة'),
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'Irrigation advice', 'نصائح الري'),
  ((SELECT id FROM users WHERE email = 'engineer@smartplant.com'), 'Home garden consultation', 'استشارة حديقة منزلية');

-- Elena's addresses
INSERT INTO addresses (user_id, label, city, street, phone, lat, lng, is_default) VALUES
  ((SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'Home', 'Nablus', 'Rafidia St. 14', '+970 59 123 4567', 32.2262, 35.2381, true),
  ((SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'Work', 'Ramallah', 'Al-Irsal St., Building 3', '+970 59 123 4567', 31.9073, 35.2069, false);

-- Two sample orders: one on the way with Baraa, one delivered
INSERT INTO orders (code, customer_id, status, ship_label, ship_city, ship_street, ship_phone,
                    ship_lat, ship_lng, delivery_fee, courier_id, created_at, picked_up_at, delivered_at) VALUES
  ('SP-1042', (SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'shipped', 'Home', 'Nablus', 'Rafidia St. 14', '+970 59 123 4567',
   32.2262, 35.2381, 5, (SELECT id FROM users WHERE email = 'baraa@smartplant.com'), now() - interval '1 day', now() - interval '2 hours', NULL),
  ('SP-1041', (SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'delivered', 'Home', 'Nablus', 'Rafidia St. 14', '+970 59 123 4567',
   32.2262, 35.2381, 0, (SELECT id FROM users WHERE email = 'baraa@smartplant.com'), now() - interval '9 days', now() - interval '8 days', now() - interval '8 days');
INSERT INTO order_items (order_id, product_id, name, image_asset, unit_price, quantity) VALUES
  ((SELECT id FROM orders WHERE code = 'SP-1042'), 'snake-plant', 'Snake Plant', 'assets/images/snake_plant_laurentii.jpg', 26.00, 1),
  ((SELECT id FROM orders WHERE code = 'SP-1041'), 'monstera', 'Monstera Deliciosa', 'assets/images/store_monstera.jpg', 34.00, 1),
  ((SELECT id FROM orders WHERE code = 'SP-1041'), 'nordic-pot', 'Nordic Pot (8")', 'assets/images/store_nordic_pot.jpg', 22.00, 1);

-- Other customers' orders: one waiting for a courier, one assigned to
-- Mohammad, and one he already delivered.
INSERT INTO orders (code, customer_id, status, payment, ship_label, ship_city, ship_street, ship_phone,
                    ship_lat, ship_lng, delivery_fee, courier_id, created_at, picked_up_at, delivered_at) VALUES
  ('SP-1043', (SELECT id FROM users WHERE full_name = 'Omar Khaled'), 'processing', 'cash_on_delivery',
   'Home', 'Jenin', 'Haifa St. 3', '+970 56 222 1111', 32.4628, 35.2985, 5, NULL,
   now() - interval '5 hours', NULL, NULL),
  ('SP-1044', (SELECT id FROM users WHERE full_name = 'Adam Nasser'), 'processing', 'card_on_delivery',
   'Home', 'Ramallah', 'Al-Masyoun, Building 7', '+970 59 444 3333', 31.8945, 35.1934, 0,
   (SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), now() - interval '3 hours', NULL, NULL),
  ('SP-1040', (SELECT id FROM users WHERE full_name = 'Lina Saleh'), 'delivered', 'card_on_delivery',
   'Home', 'Bethlehem', 'Manger St. 21', '+970 59 333 2222', 31.7043, 35.2071, 0,
   (SELECT id FROM users WHERE email = 'mohammad@smartplant.com'), now() - interval '1 day',
   now() - interval '22 hours', now() - interval '21 hours');
INSERT INTO order_items (order_id, product_id, name, image_asset, unit_price, quantity) VALUES
  ((SELECT id FROM orders WHERE code = 'SP-1043'), 'monstera', 'Monstera Deliciosa', 'assets/images/store_monstera.jpg', 34.00, 1),
  ((SELECT id FROM orders WHERE code = 'SP-1044'), 'bird-of-paradise', 'Bird of Paradise', 'assets/images/store_bird_of_paradise.jpg', 58.00, 1),
  ((SELECT id FROM orders WHERE code = 'SP-1040'), 'fiddle-leaf-fig', 'Fiddle Leaf Fig', 'assets/images/fiddle_leaf_fig.jpg', 45.00, 1),
  ((SELECT id FROM orders WHERE code = 'SP-1040'), 'neem-spray', 'Organic Neem Spray', 'icon:spray', 14.50, 2);

-- Elena's garden
INSERT INTO garden_plants (user_id, name, plant_type, light, water_every_days, last_watered) VALUES
  ((SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'Monstera Deliciosa', 'Monstera', 'indirect', 7, current_date - 6),
  ((SELECT id FROM users WHERE email = 'elena.rossi@botanica.io'), 'Snake Plant Laurentii', 'Sansevieria', 'low', 14, current_date - 3);

COMMIT;
