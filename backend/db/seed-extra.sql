-- More sample data: Elena's third plant and watering history, the
-- engineer's reviews, visits and chats. Part of `npm run db:setup`, and
-- added to older databases by `node db/migrate-2.js`.

-- Elena's garden: Peace Lily, and a watering history for every plant.
INSERT INTO garden_plants (user_id, name, plant_type, light, water_every_days, last_watered, image_path)
SELECT u.id, 'Peace Lily', 'Spathiphyllum', 'medium', 5, now() - interval '6 days',
       'assets/images/store_peace_lily.jpg'
FROM users u WHERE u.email = 'elena.rossi@botanica.io'
  AND NOT EXISTS (SELECT 1 FROM garden_plants g WHERE g.user_id = u.id AND g.name = 'Peace Lily');

UPDATE garden_plants SET image_path = 'assets/images/snake_plant_laurentii.jpg'
WHERE name = 'Snake Plant Laurentii' AND image_path IS NULL;

INSERT INTO garden_events (plant_id, kind, created_at)
SELECT g.id, 'watered', g.last_watered FROM garden_plants g
WHERE g.last_watered IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM garden_events e WHERE e.plant_id = g.id);

-- Reviews of the engineer.
INSERT INTO expert_reviews (expert_id, user_id, stars, body, created_at)
SELECT e.user_id, u.id, r.stars, r.body, now() - r.ago
FROM experts e
JOIN (VALUES
  ('Lina Saleh', 5, 'شخّص مشكلة التينة من الصور وأعطاني برنامج تسميد واضح. بعد أسبوعين رجعت الأوراق خضرا.', interval '6 days'),
  ('Adam Nasser', 4, 'رد بسرعة وكان صبور معي. الزيارة تأخرت نص ساعة بس الشغل منيح.', interval '19 days')
) AS r(author, stars, body, ago) ON true
JOIN users u ON u.full_name = r.author
WHERE NOT EXISTS (SELECT 1 FROM expert_reviews x WHERE x.user_id = u.id AND x.expert_id = e.user_id);

-- Visits: Omar is waiting for an answer, Elena's is accepted.
INSERT INTO visits (expert_id, customer_id, day, slot, label, city, street, phone, lat, lng, note, status)
SELECT e.user_id, u.id, current_date + v.plus, v.slot, 'Home', v.city, v.street, v.phone, v.lat, v.lng, v.note,
       v.status::visit_status
FROM experts e
JOIN (VALUES
  ('Omar Khaled', 2, '09:00 – 11:00', 'Jenin', 'Haifa St. 3', '+970 56 222 1111', 32.4628, 35.2985,
   'الحاكورة فيها بندورة وخيار، الأوراق صفرا من تحت.', 'pending'),
  ('Elena Haddad', 4, '13:00 – 15:00', 'Nablus', 'Rafidia St. 14', '+970 59 123 4567', 32.2262, 35.2381,
   'بدي أعرف شو أزرع بالبلكونة.', 'accepted')
) AS v(author, plus, slot, city, street, phone, lat, lng, note, status) ON true
JOIN users u ON u.full_name = v.author
WHERE NOT EXISTS (SELECT 1 FROM visits x WHERE x.customer_id = u.id);

-- Chats with the engineer (Elena, Omar and the admin Ahmad).
INSERT INTO chat_threads (expert_id, other_id, topic, created_at)
SELECT e.user_id, u.id, t.topic, now() - interval '3 hours'
FROM experts e
JOIN (VALUES ('elena.rossi@botanica.io', 'Peace Lily'),
             ('ahmad@smartplant.com', 'Drip kits'),
             ('omar.khaled@example.com', 'Tomatoes')) AS t(email, topic) ON true
JOIN users u ON u.email = t.email
ON CONFLICT (expert_id, other_id) DO NOTHING;

INSERT INTO chat_messages (thread_id, sender_id, body, sent_at, read_at)
SELECT th.id, CASE WHEN m.from_expert THEN th.expert_id ELSE th.other_id END, m.body,
       now() - m.ago, CASE WHEN m.is_read THEN now() - m.ago END
FROM chat_threads th
JOIN users u ON u.id = th.other_id
JOIN (VALUES
  ('elena.rossi@botanica.io', false, 'مرحبا باشمهندس، أوراق الـ Peace Lily عندي صار عليها بقع بنية عالأطراف. شو السبب؟', interval '180 minutes', true),
  ('elena.rossi@botanica.io', true, 'أهلين! غالباً من الري الزايد أو مي فيها كلور. خلّي التربة تنشف من فوق قبل ما تسقي، واستعملي مي مقعّدة يوم. ابعتيلي صورة قريبة للورقة إذا ضلت.', interval '150 minutes', false),
  ('ahmad@smartplant.com', false, 'مرحبا باشمهندس محمود، بدنا نضيف أطقم ري بالتنقيط للمتجر. بتقدر تقترحلنا شو الأنسب للبلكونات؟', interval '60 minutes', false),
  ('omar.khaled@example.com', false, 'البندورة بالحاكورة أوراقها صفرا من تحت. بدها سماد؟', interval '30 minutes', false)
) AS m(email, from_expert, body, ago, is_read) ON m.email = u.email
WHERE NOT EXISTS (SELECT 1 FROM chat_messages x WHERE x.thread_id = th.id);
