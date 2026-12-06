# Builds catalog.json, the store's real catalog (prices in shekels).
# Edit the lists below, then:  python db/make_catalog.py  and  node db/load-catalog.js
#
# Each product: (id, company, name_ar, name_en, desc_ar, desc_en, price,
#                stock, categories, care, treats, badge, photo search)
# care = (light, water_every_days, difficulty, pet_safe) or None.
import json
import os

# The five real companies, from their own Facebook pages (name, city, phone,
# address, logo). Products marked "seen on their page" are the ones they post
# about; the rest are the kind of thing each one sells. Prices are our
# estimates: ask each company for its real price list.
COMPANIES = {
    # key: name, city, phone, address, logo, account email (demo login) or None
    'arafeh': dict(name='مشتل عرفة – نابلس', city='Nablus', phone='',
                   address='نابلس، شارع فيصل، بجانب المجمع الشرقي',
                   logo='assets/images/logos/arafeh.jpg', email='greenroots@smartplant.com'),
    'sabi': dict(name='Agricare – شركة السبع انترناشيونال', city='Qalqilya', phone='0595 196 477',
                 address='قلقيلية، شارع السبع (sabi.ps)',
                 logo='assets/images/logos/sabi.jpg', email=None),
    'miqdadi': dict(name='Agrimatco Palestine – مقدادي', city=None, phone='04 243 4041',
                    address='', logo='assets/images/logos/miqdadi.jpg', email=None),
    'uf': dict(name='شركة يو اف (YF) للمواد الزراعية', city='Tulkarm', phone='0599 826 552',
               address='طولكرم، شارع نابلس',
               logo='assets/images/logos/uf.jpg', email='olive@smartplant.com'),
    'khilfeh': dict(name='محلات خلفة للمواد الزراعية وتنسيق الحدائق', city='Nablus',
                    phone='059 856 0575',
                    address='نابلس، أرض الغزالية مقابل الغرفة التجارية · فرع دوار الحسبة',
                    logo='assets/images/logos/khilfeh.jpg', email='ceramics@smartplant.com'),
}

E, M, X = 'easy', 'moderate', 'expert'

P = []
def add(*row):
    P.append(row)

# ── Fruit trees: olive, fig, prickly pear and the trees of our land ──
T = ['outdoor', 'trees']
add('olive-nabali-baladi', 'arafeh', 'زيتون نبالي بلدي', 'Nabali Baladi olive',
    'أشهر صنف زيتون بفلسطين، بيتحمّل العطش وزيته ممتاز. شتلة عمر سنتين جاهزة للزراعة.',
    "Palestine's best-known olive: drought-hardy with excellent oil. A two-year-old sapling.",
    35, 60, T, ('bright', 14, E, True), [], 'Baladi', 'Olea europaea young tree')
add('olive-nabali-mohassan', 'arafeh', 'زيتون نبالي محسّن', 'Improved Nabali olive',
    'نبالي محسّن بيحمل بدري وإنتاجه أعلى، مناسب للزيت والكبيس.',
    'An improved Nabali that bears early and more: good for oil and pickling.',
    40, 45, T, ('bright', 14, E, True), [], 'Popular', 'olive tree sapling')
add('olive-souri', 'arafeh', 'زيتون سوري', 'Souri olive',
    'صنف أصيل من شمال فلسطين، حبه صغير وزيته غني ومرّ خفيف.',
    'An old northern variety: small fruit, rich slightly bitter oil.',
    40, 30, T, ('bright', 14, E, True), [], 'Heritage', 'olive grove trees')
add('olive-mature', 'arafeh', 'زيتونة معمّرة للحديقة (15 سنة)', 'Mature garden olive (15 yrs)',
    'شجرة زيتون كبيرة جاهزة، بتعطي ظل وحب من أول سنة. السعر بيشمل التحميل.',
    'A big ready olive tree that gives shade and fruit from year one. Loading included.',
    900, 4, T, ('bright', 21, E, True), [], 'Statement', 'old olive tree')
add('fig-khdari', 'arafeh', 'تين خضاري', 'Khdari fig',
    'تين أخضر حلو، من أطيب أصناف بلادنا. بيحمل بالصيف.',
    'A sweet green fig, one of our finest. Fruits in summer.',
    30, 40, T, ('bright', 7, E, True), [], 'Baladi', 'Ficus carica green fig fruit')
add('fig-swadi', 'arafeh', 'تين سوادي', 'Swadi fig',
    'تين أسود عسلي، بيصلح للأكل والتجفيف.',
    'A dark honey-sweet fig, for eating fresh or drying.',
    30, 35, T, ('bright', 7, E, True), [], 'Baladi', 'Ficus carica black figs')
add('fig-mwazi', 'arafeh', 'تين موازي', 'Mwazi fig',
    'صنف فلسطيني قديم، ثمره كبير ولونه بنفسجي.',
    'An old Palestinian variety with large purple fruit.',
    30, 25, T, ('bright', 7, E, True), [], 'Heritage', 'fig tree with fruits')
add('prickly-pear', 'arafeh', 'صبر (تين شوكي)', 'Prickly pear (sabr)',
    'رمز الصمود بأرضنا، ما بدّه مي تقريباً وثمره بيطلع آخر الصيف.',
    'A symbol of steadfastness on our land: needs almost no water, fruits in late summer.',
    25, 40, T + ['succulents'], ('bright', 21, E, False), [], 'Sumud', 'Opuntia ficus-indica fruits')
add('lemon-baladi', 'arafeh', 'ليمون بلدي', 'Baladi lemon',
    'ليمون بلدي عصيري، بيحمل أكثر من مرة بالسنة.',
    'Juicy local lemon that fruits more than once a year.',
    45, 30, T, ('bright', 4, M, True), [], 'Baladi', 'Citrus limon tree fruit')
add('pomegranate', 'arafeh', 'رمان', 'Pomegranate',
    'رمان أحمر حامض-حلو، بيتحمّل الحر والعطش.',
    'Red sweet-sour pomegranate that handles heat and dry spells.',
    35, 30, T, ('bright', 7, E, True), [], 'Fruit', 'Punica granatum fruit tree')
add('grape-dabouki', 'arafeh', 'دالية عنب دابوقي (خليلي)', 'Dabouki grapevine (Hebron)',
    'صنف عنب الخليل المشهور، بيصلح للأكل وورقه للمحاشي.',
    "Hebron's famous grape: for eating, and its leaves for stuffing.",
    30, 35, T, ('bright', 5, M, True), [], 'Hebron', 'Vitis vinifera grapes vine')
add('apricot-mestkawi', 'arafeh', 'مشمش مستكاوي', 'Mestkawi apricot',
    'مشمش بلدي عطري، بيطلع بأيار.',
    'Fragrant local apricot, ripe in May.',
    35, 25, T, ('bright', 7, M, True), [], 'Baladi', 'apricot tree fruits')
add('almond', 'arafeh', 'لوز', 'Almond',
    'لوز بيزهر بشباط وبيتحمّل الأرض الصخرية.',
    'Blooms in February and grows in rocky ground.',
    35, 25, T, ('bright', 14, E, True), [], 'Fruit', 'Prunus dulcis almond blossom')
add('date-medjool', 'arafeh', 'نخلة مجهول (فسيلة)', 'Medjool date palm (offshoot)',
    'فسيلة مجهول من أريحا، بتحب الحر والشمس.',
    'A Medjool offshoot from Jericho; loves heat and sun.',
    150, 12, T, ('bright', 7, M, True), [], 'Jericho', 'Medjool date palm')

# ── Herbs of our kitchen ──
H = ['outdoor', 'petFriendly']
add('herb-zaatar', 'arafeh', 'زعتر بلدي (شتلة)', "Za'atar plant",
    'الزعتر الفلسطيني الأصلي، للزيت والزعتر والمناقيش.',
    "The real Palestinian za'atar, for oil and man'oushe.",
    8, 80, H, ('bright', 7, E, True), [], 'Baladi', 'Origanum syriacum plant')
add('herb-maramia', 'arafeh', 'ميرمية (شتلة)', 'Sage plant',
    'ميرمية للشاي، بتحب الشمس وما بدها سقاية كثير.',
    'Sage for tea; loves sun and little water.',
    8, 80, H, ('bright', 7, E, True), [], 'Herb', 'Salvia fruticosa')
add('herb-naana', 'arafeh', 'نعنع (شتلة)', 'Mint plant',
    'نعنع للشاي والسلطة، بيكبر بسرعة.',
    'Mint for tea and salads; grows fast.',
    6, 80, H, ('medium', 3, E, True), [], 'Herb', 'Mentha spicata plant')
add('herb-rosemary', 'arafeh', 'حصالبان (إكليل الجبل)', 'Rosemary',
    'نبتة عطرية دائمة الخضرة، ريحتها حلوة بالحديقة.',
    'An evergreen fragrant herb for the garden.',
    10, 50, H, ('bright', 10, E, True), [], 'Herb', 'Rosmarinus officinalis plant')
add('herb-basil', 'arafeh', 'ريحان (حبق)', 'Basil',
    'ريحان للمطبخ والشباك، بيحب الدفا.',
    'Basil for the kitchen and the windowsill; likes warmth.',
    6, 60, H, ('bright', 3, E, True), [], 'Herb', 'Ocimum basilicum plant')

# ── Indoor and rare plants ──
I = ['indoor']
add('monstera', 'arafeh', 'مونستيرا ديليسيوسا', 'Monstera deliciosa',
    'نبتة داخلية بأوراق كبيرة مشقوقة، سهلة وسريعة النمو.',
    'Big split leaves; an easy, fast-growing houseplant.',
    65, 20, I, ('indirect', 7, E, False), [], 'Best seller', 'Monstera deliciosa leaves')
add('snake-plant', 'arafeh', 'سانسيفيريا (لسان الحما)', 'Snake plant',
    'بتعيش بضو قليل وسقاية قليلة، وبتنقّي الهوا.',
    'Lives in low light with little water and cleans the air.',
    45, 25, I + ['lowLight', 'airPurifying'], ('low', 14, E, False), [], 'Easy care', 'Sansevieria trifasciata')
add('zz-plant', 'arafeh', 'زاميا (ZZ)', 'ZZ plant',
    'أوراق لامعة، بتتحمّل الإهمال والضو القليل.',
    'Glossy leaves that forgive neglect and low light.',
    55, 20, I + ['lowLight'], ('low', 14, E, False), [], 'Easy care', 'Zamioculcas zamiifolia')
add('peace-lily', 'arafeh', 'سباثيفيلم (زنبق السلام)', 'Peace lily',
    'زهر أبيض ونبتة بتنقّي الهوا، بتحكيلك إمتى عطشانة.',
    'White blooms, air-cleaning, and it droops when thirsty.',
    40, 25, I + ['lowLight', 'airPurifying'], ('medium', 5, E, False), [], 'Air purifying', 'Spathiphyllum flower')
add('pothos', 'arafeh', 'بوتس ذهبي', 'Golden pothos',
    'متسلقة سهلة، بتنزل من الرفوف وبتعيش بأي زاوية.',
    'An easy trailing plant for shelves and any corner.',
    25, 30, I + ['lowLight', 'airPurifying'], ('medium', 7, E, False), [], 'Easy care', 'Epipremnum aureum')
add('spider-plant', 'arafeh', 'كلوروفيتوم (نبتة العنكبوت)', 'Spider plant',
    'آمنة للقطط، وبتعطي نبتات صغيرة بتقدر تزرعها.',
    'Cat-safe, and it gives little plantlets to grow on.',
    20, 30, I + ['petFriendly', 'airPurifying'], ('indirect', 5, E, True), [], 'Pet safe', 'Chlorophytum comosum')
add('aloe-vera', 'arafeh', 'ألوفيرا (صبّار الجروح)', 'Aloe vera',
    'عصاريّة طبية، جلها للحروق والبشرة.',
    'A medicinal succulent whose gel soothes burns and skin.',
    20, 30, I + ['succulents'], ('bright', 14, E, False), [], 'Succulent', 'Aloe vera plant')
add('echeveria', 'arafeh', 'إشيفيريا', 'Echeveria',
    'عصاريّة على شكل وردة، حلوة للمكتب.',
    'A rosette succulent, lovely on a desk.',
    15, 40, ['succulents', 'petFriendly'], ('bright', 14, E, True), [], 'Succulent', 'Echeveria succulent')
R = ['indoor', 'rare']
add('alocasia-black-velvet', 'arafeh', 'ألوكاسيا بلاك فيلفت', 'Alocasia Black Velvet',
    'أوراق مخملية سودا بعروق فضية، نادرة وبدها رطوبة.',
    'Velvety black leaves with silver veins; rare and humidity-loving.',
    180, 5, R, ('indirect', 7, X, False), [], 'Rare', 'Alocasia reginula')
add('monstera-albo', 'arafeh', 'مونستيرا ألبو (مبرقشة)', 'Monstera Albo (variegated)',
    'كل ورقة إلها رسمة أبيض مختلفة، من أندر النباتات الداخلية.',
    'Every leaf has its own white marbling: one of the rarest houseplants.',
    450, 3, R, ('indirect', 7, X, False), [], 'Rare', 'Monstera deliciosa variegata')
add('philodendron-pink-princess', 'arafeh', 'فيلوديندرون بينك برنسس', 'Philodendron Pink Princess',
    'أوراق غامقة عليها بقع زهرية، مطلوبة كثير.',
    'Dark leaves splashed with pink; much sought after.',
    220, 4, R, ('indirect', 7, M, False), [], 'Rare', 'Philodendron Pink Princess')
add('anthurium-crystallinum', 'arafeh', 'أنثوريوم كريستالينوم', 'Anthurium crystallinum',
    'أوراق قلبية مخملية بعروق بيضا بتلمع.',
    'Velvety heart leaves with glowing white veins.',
    160, 4, R, ('indirect', 5, X, False), [], 'Rare', 'Anthurium crystallinum')

# ── Seeds (local varieties first) ──
S = ['seeds']
for sid, ar, en, dar, den, price, q in [
    ('seeds-tomato-baladi', 'بذور بندورة بلدية', 'Baladi tomato seeds', 'بندورة بلدية بطعمها الأصلي، 50 بذرة.', 'Old local tomato, real taste. 50 seeds.', 8, 'tomato seeds'),
    ('seeds-faqous', 'بذور فقوس بلدي', 'Baladi faqous seeds', 'الفقوس البلدي للصيف، 30 بذرة.', 'Local snake cucumber for summer. 30 seeds.', 10, 'Cucumis melo flexuosus'),
    ('seeds-kousa', 'بذور كوسا بلدية', 'Baladi zucchini seeds', 'كوسا للمحاشي، 25 بذرة.', 'Zucchini for stuffing. 25 seeds.', 8, 'zucchini seeds'),
    ('seeds-bamia', 'بذور بامية بلدية', 'Baladi okra seeds', 'بامية صغيرة طرية، 40 بذرة.', 'Small tender okra. 40 seeds.', 8, 'okra seeds'),
    ('seeds-jadou3i', 'بذور بطيخ جدوعي', "Jadou'i watermelon seeds", 'بطيخ جنين المشهور، 20 بذرة.', "Jenin's famous watermelon. 20 seeds.", 12, 'watermelon seeds'),
    ('seeds-mloukhia', 'بذور ملوخية', 'Mloukhia seeds', 'ملوخية خضرا للطبيخ، 10 غرام.', 'Jute mallow for cooking. 10 g.', 6, 'Corchorus olitorius'),
    ('seeds-pepper', 'بذور فلفل حار', 'Hot pepper seeds', 'فلفل حار بلدي، 40 بذرة.', 'Local hot pepper. 40 seeds.', 8, 'chili pepper seeds'),
    ('seeds-zaatar', 'بذور زعتر بلدي', "Za'atar seeds", 'ازرع زعترك من البذر، 1 غرام.', "Grow your own za'atar. 1 g.", 12, 'Origanum syriacum flowers'),
]:
    add(sid, 'miqdadi', ar, en, dar, den, price, 100, S, None, [], 'Seeds', q)

# ── Pots from Hebron ──
C = ['ceramics']
for pid, ar, en, dar, den, price, stock, q in [
    ('pot-hebron-small', 'قوار فخار خليلي صغير (15 سم)', 'Hebron clay pot, small (15 cm)', 'فخار أحمر مشغول بالخليل، بيتنفّس وبيحمي الجذور.', 'Red clay made in Hebron; breathes and protects roots.', 15, 60, 'terracotta flower pot'),
    ('pot-hebron-large', 'قوار فخار خليلي كبير (35 سم)', 'Hebron clay pot, large (35 cm)', 'للأشجار الصغيرة والليمون بالبلكونة.', 'For small trees and a balcony lemon.', 45, 30, 'large terracotta pot'),
    ('pot-hebron-painted', 'قوار خزف خليلي مزخرف', 'Painted Hebron ceramic pot', 'خزف مرسوم باليد بالرسومات الخليلية الزرقا.', 'Hand-painted with the blue Hebron patterns.', 60, 20, 'Hebron ceramics'),
    ('pot-jarra', 'جرّة فخار للزينة', 'Clay jar (decor)', 'جرّة فخار تقليدية لزاوية الحديقة.', 'A traditional clay jar for a garden corner.', 70, 15, 'clay amphora jar'),
    ('pot-plastic', 'قوار بلاستيك مع صحن (25 سم)', 'Plastic pot with saucer (25 cm)', 'خفيف ورخيص للشتلات.', 'Light and cheap, for seedlings.', 8, 100, 'plastic flower pot'),
    ('planter-balcony', 'حوض زراعة للبلكونة (60 سم)', 'Balcony planter (60 cm)', 'للأعشاب والزهور على الشباك.', 'For herbs and flowers on the ledge.', 25, 40, 'balcony planter box'),
    ('grow-bags', 'أكياس زراعة قماش (3 حبات)', 'Fabric grow bags (3)', 'للبندورة والبطاطا على السطح.', 'For rooftop tomatoes and potatoes.', 20, 50, 'fabric grow bag'),
]:
    add(pid, 'arafeh', ar, en, dar, den, price, stock, C, None, [], 'Pots', q)

# ── Farm tools ──
L = ['tools']
for tid, ar, en, dar, den, price, stock, q in [
    ('tool-pruning-shears', 'مقص تقليم', 'Pruning shears', 'مقص حاد للأغصان لحد 2 سم.', 'Sharp shears for branches up to 2 cm.', 45, 40, 'pruning shears'),
    ('tool-loppers', 'مقص تقليم طويل', 'Loppers', 'للأغصان الغليظة بالزيتون والتين.', 'For thick olive and fig branches.', 85, 20, 'loppers garden tool'),
    ('tool-pruning-saw', 'منشار تقليم يدوي', 'Pruning saw', 'منشار قابل للطي لتقليم الزيتون.', 'A folding saw for pruning olives.', 55, 25, 'pruning saw'),
    ('tool-tooriyeh', 'طوريّة', 'Hoe (tooriyeh)', 'للتعشيب وفتح الأرض حوالين الشجر.', 'For weeding and opening soil around trees.', 40, 30, 'garden hoe tool'),
    ('tool-trowel', 'كريك يدوي', 'Hand trowel', 'للزراعة بالقواوير والأحواض.', 'For planting in pots and beds.', 18, 50, 'garden trowel'),
    ('tool-backpack-sprayer', 'رشاش ظهري 16 لتر', 'Backpack sprayer 16 L', 'لرش الأدوية والأسمدة الورقية.', 'For spraying treatments and foliar feeds.', 160, 15, 'backpack sprayer'),
    ('tool-olive-net', 'مفرش قطف زيتون (6×8 م)', 'Olive harvest net (6x8 m)', 'مفرش قوي تحت الشجرة وقت القطف.', 'A strong net under the tree at harvest.', 60, 40, 'olive harvest nets'),
    ('tool-olive-comb', 'مشط قطف زيتون', 'Olive picking rake', 'مشط بلاستيك للقطف السريع.', 'A plastic rake for quick picking.', 10, 80, 'olive harvesting rake'),
    ('tool-olive-ladder', 'سلم ألمنيوم للقطف (3 م)', 'Aluminium picking ladder (3 m)', 'سلم خفيف بثلاث أرجل للأرض المايلة.', 'A light three-leg ladder for sloped ground.', 280, 8, 'orchard ladder'),
    ('tool-sacks', 'شوالات خيش للزيتون (10)', 'Jute olive sacks (10)', 'لنقل الزيتون للمعصرة.', 'For taking olives to the press.', 25, 60, 'jute sacks'),
    ('tool-gloves', 'كفوف زراعة', 'Gardening gloves', 'كفوف مريحة ضد الشوك.', 'Comfortable, thorn-proof gloves.', 12, 80, 'gardening gloves'),
    ('tool-watering-can', 'مرش مي (10 لتر)', 'Watering can (10 L)', 'للسقاية الناعمة للشتلات.', 'Gentle watering for seedlings.', 25, 40, 'watering can'),
    ('tool-hose', 'خرطوم مي 20 متر', 'Garden hose 20 m', 'خرطوم مرن مع رشاش.', 'A flexible hose with a spray nozzle.', 55, 30, 'garden hose'),
]:
    add(tid, 'khilfeh', ar, en, dar, den, price, stock, L, None, [], 'Tools', q)

# ── Irrigation (Makalde) ──
for iid, ar, en, dar, den, price, stock in [
    ('irr-drip-kit', 'طقم ري بالتنقيط للحديقة (20 شجرة)', 'Garden drip kit (20 trees)',
     'خرطوم 16 مم ونقاطات ووصلات، بيوفّر المي للزيتون والشجر.', '16 mm pipe, drippers and fittings; saves water for olives and trees.', 95, 20),
    ('irr-drip-pipe', 'خرطوم تنقيط 16 مم (50 م)', 'Drip line 16 mm (50 m)',
     'خرطوم تنقيط بنقاطات كل 30 سم للخضار.', 'Drip line with drippers every 30 cm, for vegetables.', 60, 30),
    ('irr-timer', 'ساعة ري أوتوماتيكية', 'Automatic irrigation timer',
     'بتفتح وبتسكّر المي لحالها بالمواعيد اللي بتحددها.', 'Opens and closes the water on its own, on your schedule.', 120, 15),
    ('irr-filter', 'فلتر ري شبكي 3/4"', 'Irrigation screen filter 3/4"',
     'بيحمي النقاطات من الانسداد.', 'Keeps drippers from clogging.', 35, 25),
]:
    add(iid, 'khilfeh', ar, en, dar, den, price, stock, ['tools'], None, [], 'Irrigation', 'drip irrigation')

# ── Treatments (real products; always follow the label) ──
D = ['treatments']
for did, ar, en, dar, den, price, treats, q in [
    ('kocide-2000', 'كوسايد 2000 (هيدروكسيد النحاس)', 'Kocide 2000 (copper hydroxide)',
     'مبيد فطري نحاسي لعين الطاووس على الزيتون وبقع الأوراق واللفحة. 250 غم.',
     'Copper fungicide for olive peacock spot, leaf spots and blight. 250 g.', 35, ['fungus', 'bacteria'], 'copper fungicide'),
    ('thiovit-jet', 'ثيوفيت جت (كبريت ميكروني)', 'Thiovit Jet (micronised sulfur)',
     'كبريت قابل للبلل للبياض الدقيقي على العنب والخضار. 1 كغم.',
     'Wettable sulfur for powdery mildew on vines and vegetables. 1 kg.', 25, ['fungus'], 'sulfur fungicide powder'),
    ('topas-100', 'توباز 100 (بنكونازول)', 'Topas 100 EC (penconazole)',
     'مبيد فطري جهازي للبياض الدقيقي على العنب والقرعيات. 100 مل.',
     'Systemic fungicide for powdery mildew on vines and squash. 100 ml.', 55, ['fungus'], 'powdery mildew leaves'),
    ('score-250', 'سكور 250 (ديفينوكونازول)', 'Score 250 EC (difenoconazole)',
     'لعين الطاووس والتبقعات على الزيتون والأشجار المثمرة. 100 مل.',
     'For peacock spot and leaf spots on olives and fruit trees. 100 ml.', 65, ['fungus'], 'olive peacock spot'),
    ('ridomil-gold', 'ريدوميل جولد (ميتالاكسيل-م)', 'Ridomil Gold (metalaxyl-M)',
     'لعفن الجذور وتعفّن الرقبة والبياض الزغبي. 250 مل.',
     'For root and collar rot and downy mildew. 250 ml.', 70, ['rot', 'fungus'], 'root rot plant'),
    ('tracer-spinosad', 'تريسر (سبينوساد)', 'Tracer (spinosad)',
     'لذبابة ثمار الزيتون وديدان الخضار، من أصل طبيعي. 50 مل.',
     'For the olive fruit fly and caterpillars; of natural origin. 50 ml.', 90, ['pests'], 'olive fruit fly Bactrocera oleae'),
    ('dipel-bt', 'ديبل (باسيلس ثورينجينسيس)', 'DiPel DF (Bacillus thuringiensis)',
     'مبيد حيوي لعثة الزيتون والديدان، آمن على النحل. 100 غم.',
     'A biological for olive moth and caterpillars, safe for bees. 100 g.', 45, ['pests'], 'caterpillar on leaf'),
    ('neemazal', 'نيم أزال (زيت النيم)', 'NeemAzal-T/S (neem)',
     'مبيد طبيعي للمن والذبابة البيضاء والتربس. 100 مل.',
     'Natural control of aphids, whitefly and thrips. 100 ml.', 60, ['pests', 'fungus'], 'neem oil'),
    ('summer-oil', 'زيت صيفي معدني', 'Summer mineral oil',
     'للحشرات القشرية والمن والعنكبوت على الحمضيات والزيتون. 1 لتر.',
     'For scale insects, aphids and mites on citrus and olives. 1 L.', 35, ['pests'], 'scale insects on branch'),
    ('potassium-soap', 'صابون بوتاسي زراعي', 'Agricultural potassium soap',
     'بيقضي على المن والبق الدقيقي باللمس، وآمن على الأعشاب. 1 لتر.',
     'Kills aphids and mealybugs on contact; herb-safe. 1 L.', 30, ['pests'], 'aphids on plant'),
    ('yellow-traps', 'مصائد صفراء لاصقة (10)', 'Yellow sticky traps (10)',
     'لذبابة الفطر والذبابة البيضاء حوالين النباتات.', 'For fungus gnats and whitefly around plants.', 15, ['pests'], 'yellow sticky trap'),
    ('olive-fly-traps', 'مصائد ذبابة الزيتون (5)', 'Olive fly traps (5)',
     'مصائد بطُعم لمراقبة ذبابة ثمار الزيتون وتقليلها.', 'Baited traps to watch and cut down olive fruit fly.', 25, ['pests'], 'McPhail trap'),
]:
    add(did, 'sabi', ar, en, dar, den, price, 30, D, None, treats, 'Treatment', q)

# ── BRANDT products Sabi International lists for Palestine (brandt.co/palestine) ──
add('brandt-saf-t-side', 'sabi', 'سيف-تي-سايد (زيت بترولي) – BRANDT', 'BRANDT Saf-T-Side (petroleum oil)',
    'زيت رش بترولي للحشرات القشرية والمن والعنكبوت الأحمر على الحمضيات والزيتون. 1 لتر.',
    'Spray oil for scale insects, aphids and spider mites on citrus and olives. 1 L.',
    55, 30, ['treatments'], None, ['pests'], 'BRANDT', 'horticultural oil spray')
add('brandt-sesamin', 'sabi', 'سيسامين (زيت السمسم) – BRANDT', 'BRANDT Sesamin (sesame oil)',
    'زيت سمسم طبيعي للحشرات الناعمة والبياض الدقيقي. 1 لتر.',
    'Natural sesame oil for soft-bodied insects and powdery mildew. 1 L.',
    60, 30, ['treatments'], None, ['pests', 'fungus'], 'BRANDT', 'sesame oil')
add('brandt-biomaster', 'sabi', 'بايوماستر (سماد سائل) – BRANDT', 'BRANDT Biomaster (liquid fertilizer)',
    'سماد سائل بيقوّي النمو والجذور، للخضار والأشجار. 1 لتر.',
    'Liquid fertilizer for stronger growth and roots, for vegetables and trees. 1 L.',
    50, 40, ['fertilizers'], None, ['nutrients'], 'BRANDT', 'liquid fertilizer')

# ── Seen on the companies' own pages ──
# Agricare – Sabi International
add('carial-flex', 'sabi', 'كاريال فليكس (سينجنتا)', 'Carial Flex (Syngenta)',
    'حماية مزدوجة ضد البياض الزغبي واللفحة المتأخرة على البندورة والبطاطا والخيار.',
    'Two-way protection against downy mildew and late blight on tomatoes, potatoes and cucumbers.',
    85, 25, ['treatments'], None, ['fungus'], 'Syngenta', 'late blight tomato leaves')
add('root-conditioner', 'sabi', 'رووت كونديشينر (منشّط جذور)', 'Root Conditioner',
    'انطلاقة قوية بتبلش من الجذور للشتلات الجديدة.',
    'A strong start from the roots for new seedlings.',
    55, 30, ['fertilizers'], None, ['nutrients'], 'Roots', 'plant roots')
add('seeds-balta', 'sabi', 'بذور بالتا الأحمر (سينجنتا)', 'Balta red seeds (Syngenta)',
    'صنف هجين: عقد مستمر وتلوين سريع وأداء مميز بالحقل.',
    'Hybrid variety: continuous fruit set, fast colouring, strong field performance.',
    45, 40, ['seeds'], None, [], 'Syngenta', 'red bell pepper')
add('seeds-kiroy', 'sabi', 'بذور كيروي الأصفر (سينجنتا)', 'Kiroy yellow seeds (Syngenta)',
    'صنف هجين أصفر: عقد مستمر وتلوين سريع.',
    'Yellow hybrid: continuous fruit set and fast colouring.',
    45, 40, ['seeds'], None, [], 'Syngenta', 'yellow bell pepper')
add('seeds-melon-power', 'sabi', 'بذور شمام باور', 'Power melon seeds',
    'إنتاج أعلى وجودة بيميزها الطعم.', 'Higher yield and a taste you notice.',
    40, 40, ['seeds'], None, [], 'Seeds', 'cantaloupe melon')
# Agrimatco Palestine – Miqdadi
add('felco-7', 'miqdadi', 'مقص تقليم FELCO رقم 7', 'FELCO No. 7 pruning shears',
    'مقص سويسري احترافي للتقليم بتصميم مريح ودقيق.',
    'Professional Swiss pruning shears, comfortable and precise.',
    260, 15, ['tools'], None, [], 'FELCO', 'Felco pruning shears')
add('seeds-kousa-lama', 'miqdadi', 'بذور كوسا لما Lama F1', 'Lama F1 zucchini seeds',
    'صنف كوسا هجين للزراعة المكشوفة والبيوت البلاستيكية.',
    'Hybrid zucchini for open fields and greenhouses.',
    35, 40, ['seeds'], None, [], 'F1', 'zucchini plant')
add('seeds-spinach-greenshine', 'miqdadi', 'بذور سبانخ جرين شاين (توكيتا)', 'Green Shine spinach seeds (Tokita)',
    'سبانخ من شركة توكيتا اليابانية، أوراق خضرا لامعة.',
    'Spinach from Japan\'s Tokita, with glossy green leaves.',
    30, 40, ['seeds'], None, [], 'Tokita', 'spinach leaves')
add('maxi-grow-excel', 'miqdadi', 'ماكسي جرو إكسل', 'MAXI-GROW EXCEL',
    'منشّط نمو للمحاصيل.', 'A growth booster for crops.',
    60, 30, ['fertilizers'], None, ['nutrients'], 'Growth', 'fertilizer bottle')
add('amco-calcipore', 'miqdadi', 'أمكو كالسيبور', 'AMCO CALCIPORE',
    'سماد كالسيوم للثمار.', 'A calcium feed for fruit.',
    55, 30, ['fertilizers'], None, ['nutrients'], 'Calcium', 'calcium fertilizer')
# YF agricultural materials
add('humic-up', 'uf', 'سماد هيومك أب HUMIC UP', 'HUMIC UP',
    'سماد هيوميك بيحسّن التربة وبيقوّي الجذور. وصل حديثاً.',
    'Humic fertilizer that improves soil and roots. Just arrived.',
    45, 40, ['fertilizers'], None, ['nutrients'], 'New', 'humic acid')
add('humic-plus', 'uf', 'سماد هيومك بلص HUMIC PLUS', 'HUMIC PLUS',
    'سماد هيوميك مدعّم. وصل حديثاً.', 'A boosted humic fertilizer. Just arrived.',
    50, 40, ['fertilizers'], None, ['nutrients'], 'New', 'compost soil')
add('pandora-sprayer', 'uf', 'ماكينة رش زراعية PANDORA', 'PANDORA agricultural sprayer',
    'طرمبة رش زراعية للمبيدات والأسمدة. وصلت كونتينرات جديدة.',
    'A spraying pump for treatments and feeds. New containers just in.',
    450, 8, ['tools'], None, [], 'New', 'agricultural sprayer pump')
# Arafeh Nursery
add('peperomia', 'arafeh', 'بيبروميا', 'Peperomia',
    'نبتة داخلية صغيرة وسهلة، أوراقها لحمية لامعة.',
    'A small easy houseplant with glossy fleshy leaves.',
    25, 30, ['indoor', 'petFriendly'], ('indirect', 7, E, True), [], 'Indoor', 'Peperomia obtusifolia')
add('hanging-plant', 'arafeh', 'نبتة معلّقة', 'Hanging plant',
    'نبتة متدلية بأصيص معلّق، حلوة للبلكونة والمدخل.',
    'A trailing plant in a hanging pot, for balconies and entrances.',
    45, 20, ['outdoor', 'indoor'], ('indirect', 4, E, False), [], 'Hanging', 'hanging basket plant')
add('cactus-dutch', 'arafeh', 'صبار هولندي (ألوان مختلفة)', 'Dutch cactus (mixed colours)',
    'تشكيلة صبار هولندي بعدة ألوان من زاوية الهولندي.',
    'A range of Dutch cacti in several colours.',
    20, 40, ['succulents'], ('bright', 21, E, False), [], 'Cactus', 'colorful cactus pots')
for wid, ar, en, q in [
    ('seedling-cabbage', 'شتلة ملفوف (صينية 20)', 'Cabbage seedlings (tray of 20)', 'cabbage seedlings'),
    ('seedling-cauliflower', 'شتلة زهرة/قرنبيط (صينية 20)', 'Cauliflower seedlings (tray of 20)', 'cauliflower plant'),
    ('seedling-lettuce', 'شتلة خس (صينية 20)', 'Lettuce seedlings (tray of 20)', 'lettuce seedlings'),
]:
    add(wid, 'arafeh', ar, en,
        'شتلات شتوية جاهزة للزراعة قبل المنخفض.', 'Winter seedlings ready to plant before the rain.',
        15, 40, ['outdoor'], ('bright', 3, E, True), [], 'Winter', q)

# ── More from the companies' pages (with their own photos, used with permission) ──
# Agricare – Sabi International
add('actigard', 'sabi', 'أكتيجارد 50WG (سينجنتا)', 'Actigard 50WG (Syngenta)',
    'منشّط مناعة النبات، بيقوّي دفاع النبتة ضد الأمراض الفطرية والبكتيرية.',
    "A plant activator that strengthens the plant's own defence against fungal and bacterial disease.",
    95, 20, ['treatments'], None, ['fungus', 'bacteria'], 'Syngenta', 'Actigard')
add('seeds-black-beauty', 'sabi', 'بذور باذنجان بلاك بيوتي', 'Black Beauty eggplant seeds',
    'باذنجان أسود لامع، إنتاج غزير.', 'Glossy black eggplant with a generous yield.',
    35, 40, ['seeds'], None, [], 'Seeds', 'eggplant')
add('alga-600', 'sabi', 'الجا 600 (مستخلص طحالب)', 'Alga 600 (seaweed extract)',
    'مستخلص طحالب بحرية للإنتاجية والجودة وتحمّل الإجهاد.', 'Seaweed extract for yield, quality and stress tolerance.',
    65, 30, ['fertilizers'], None, ['nutrients'], 'Seaweed', 'seaweed')
# Agrimatco Palestine – Miqdadi
add('agri-fer', 'miqdadi', 'أجري فير 6% (حديد مخلبي)', 'Agri-Fer 6% (iron chelate)',
    'شيلات الحديد بيعالج نقص الحديد واصفرار الأوراق.', 'Iron chelate that fixes iron shortage and yellow leaves.',
    55, 30, ['fertilizers'], None, ['nutrients'], 'Iron', 'iron chelate')
add('felco-611', 'miqdadi', 'منشار تقليم FELCO 611', 'FELCO 611 pruning saw',
    'منشار تقليم سويسري للأغصان الغليظة.', 'A Swiss pruning saw for thick branches.',
    150, 15, ['tools'], None, [], 'FELCO', 'pruning saw')
add('miticide', 'miqdadi', 'مايتيسايد (مبيد حشرات وعناكب)', 'Miticide (insects and mites)',
    'لمكافحة الحشرات والعناكب بمختلف المحاصيل.', 'Controls insects and mites on many crops.',
    70, 25, ['treatments'], None, ['pests'], 'Pests', 'spider mites')
add('floramite', 'miqdadi', 'فلوراميت 24 SC', 'Floramite 24 SC',
    'مبيد متخصص للعناكب، فعّال وسريع على الأطوار المتحركة.', 'A specialist miticide, fast on the moving stages.',
    120, 20, ['treatments'], None, ['pests'], 'Mites', 'spider mites leaf')
add('seeds-pea-kelvedon', 'miqdadi', 'بذور بازيلاء كيلفادون ويندر', 'Kelvedon Wonder pea seeds',
    'بازيلاء بدرية حلوة للزراعة الشتوية.', 'Sweet early peas for winter sowing.',
    25, 40, ['seeds'], None, [], 'Seeds', 'peas')
# Khilfeh
add('amcostrin', 'khilfeh', 'أمكوسترين 6% EDDHA (حديد)', 'Amcostrin 6% EDDHA (iron)',
    'حديد مخلبي عالي الثبات لاصفرار الأوراق بالأرض الكلسية. وصلت كمية جديدة.',
    'Highly stable iron chelate for yellow leaves in chalky soil. New stock just in.',
    600, 10, ['fertilizers'], None, ['nutrients'], 'New', 'iron chelate')
add('complesal-ascofol', 'khilfeh', 'كومبليسال أسكوفول (طحالب بحرية)', 'Complesal Ascofol (seaweed)',
    'مستخلص طحالب Ascophyllum nodosum، غني بالمادة العضوية والعناصر الصغرى.',
    'Ascophyllum nodosum seaweed extract, rich in organic matter and micronutrients.',
    60, 25, ['fertilizers'], None, ['nutrients'], 'Seaweed', 'seaweed')
add('multi-powder', 'khilfeh', 'ملتي بودر (خليط عناصر صغرى، 1 كغم)', 'Multi Powder (micronutrients, 1 kg)',
    'زنك وحديد ومنغنيز وبورون ونحاس وموليبدينوم بتركيبة وحدة.', 'Zinc, iron, manganese, boron, copper and molybdenum in one mix.',
    45, 30, ['fertilizers'], None, ['nutrients'], 'Micro', 'micronutrients')
add('pastel-13-13-13', 'khilfeh', 'سماد باستيل 13-13-13 + TE (10 كغم)', 'Bastyl 13-13-13 + TE (10 kg)',
    'سماد متوازن ذوّاب بالمي مع عناصر صغرى.', 'A balanced water-soluble feed with trace elements.',
    120, 20, ['fertilizers'], None, ['nutrients'], 'NPK', 'NPK fertilizer')
# Arafeh Nursery
for aid, ar, en in [
    ('apple', 'شتلة تفاح', 'Apple sapling'),
    ('guava', 'شتلة جوافة', 'Guava sapling'),
    ('raspberry', 'شتلة توت عليق', 'Raspberry plant'),
]:
    add(aid, 'arafeh', ar, en, 'شتلة مثمرة من مشتل عرفة بنابلس.', 'A fruiting plant from Arafeh Nursery, Nablus.',
        35, 20, ['outdoor', 'trees'], ('bright', 7, E, True), [], 'Fruit', aid)

# Agricare – Sabi International (more, from its photos)
add('leili-2000', 'sabi', 'ليلي 2000 (مستخلص طحالب)', 'LEILI 2000 (seaweed extract)',
    'أعلى حماية للنبات مع درجات الحرارة العالية.', 'Top protection for plants in high heat.',
    70, 30, ['fertilizers'], None, ['nutrients', 'sun'], 'Heat', 'seaweed')
add('proplant', 'sabi', 'دوتان بروبلانت (UPL)', 'Proplant (UPL)',
    'مبيد فطري جهازي، بداية صحية لمحصول قوي وآمن.', 'A systemic fungicide for a healthy start and a strong crop.',
    80, 25, ['treatments'], None, ['fungus', 'rot'], 'UPL', 'fungicide')
add('fortik-40', 'sabi', 'فورتيك-40', 'FORTIK-40',
    'لزيادة حجم وجودة ثمار الخضراوات والفواكه.', 'For bigger, better vegetables and fruit.',
    65, 30, ['fertilizers'], None, ['nutrients'], 'Quality', 'fruit')
add('biofish-412', 'sabi', 'بايوفيش 4-1-2 (أسماك وطحالب)', 'BioFish 4-1-2 (fish and seaweed)',
    'مستخلص الأسماك والطحالب البحرية من محيطات العالم إلى مزرعتك.', 'Fish and seaweed extract, from the oceans to your farm.',
    75, 30, ['fertilizers'], None, ['nutrients'], 'Organic', 'fish fertilizer')
add('switch-softguard', 'sabi', 'سويتش (سينجنتا) + سوفت جارد', 'Switch (Syngenta) + SoftGuard',
    'حماية طويلة الأمد ضد الأعفان.', 'Long-lasting protection against rot.',
    140, 15, ['treatments'], None, ['fungus', 'rot'], 'Syngenta', 'strawberry')
# Khilfeh (more, with the prices from their posts)
add('glyphosate-360', 'khilfeh', 'مبيد أعشاب جلايفوسات 360 (20 لتر)', 'Glyphosate 360 herbicide (20 L)',
    'مبيد أعشاب، تركيز 360 غم/لتر، عبوة 20 لتر.', 'Herbicide, 360 g/L, 20-litre can.',
    240, 15, ['treatments'], None, [], 'Herbicide', 'herbicide')
add('confidor-350', 'khilfeh', 'كونفيدور 350 (باير)', 'Confidor 350 (Bayer)',
    'المادة الفعالة إيميداكلوبرايد 350 غم/لتر، عبوة 500 مل.', 'Imidacloprid 350 g/L, 500 ml.',
    90, 20, ['treatments'], None, ['pests'], 'Bayer', 'insecticide')
add('phosphoric-acid', 'khilfeh', 'حامض الفوسفوريك 85% (10 لتر) – Max Growth', 'Phosphoric acid 85% (10 L) – Max Growth',
    'تركيبة 0-61-0، مصدر للفوسفور للنبات.', 'Grade 0-61-0, a phosphorus source for plants.',
    180, 15, ['fertilizers'], None, ['nutrients'], 'Phosphorus', 'fertilizer')
add('seeds-italian-veg', 'khilfeh', 'بذور خضار إيطالية (سبانخ، فجل، جرجير)', 'Italian vegetable seeds (spinach, radish, rocket)',
    'بذور خضار مميزة صناعة إيطالية، عرض لفترة محدودة.', 'Premium Italian vegetable seeds, limited offer.',
    65, 40, ['seeds'], None, [], 'Italy', 'vegetable seeds')

# ── Fertilizers ──
for fid, ar, en, dar, den, price, q in [
    ('compost-organic', 'كمبوست عضوي (25 لتر)', 'Organic compost (25 L)', 'بيحسّن التربة ويغذّيها بلطف، لكل النباتات.', 'Improves and feeds the soil gently, for all plants.', 35, 'compost soil'),
    ('manure-baladi', 'زبل بلدي مخمّر (25 كغم)', 'Aged farm manure (25 kg)', 'سماد بلدي متخمّر بدون روايح، للشجر والخضار.', 'Well-rotted farm manure, odourless, for trees and vegetables.', 30, 'manure fertilizer'),
    ('npk-20-20-20', 'سماد متوازن 20-20-20 ذوّاب (1 كغم)', 'Balanced NPK 20-20-20 (1 kg)', 'سماد ذوّاب بالمي للنمو الخضري، مع عناصر صغرى.', 'Water-soluble feed for leafy growth, with trace elements.', 45, 'NPK fertilizer granules'),
    ('urea-46', 'يوريا 46% (25 كغم)', 'Urea 46% (25 kg)', 'سماد نيتروجين للزيتون والشجر بالشتا.', 'Nitrogen for olives and trees in winter.', 120, 'urea fertilizer'),
    ('sequestrene-138', 'سيكويسترين 138 (حديد مخلبي)', 'Sequestrene 138 Fe (iron chelate)', 'بيعالج اصفرار الأوراق من نقص الحديد بأرضنا الكلسية. 250 غم.', 'Fixes yellow leaves from iron shortage in our chalky soil. 250 g.', 40, 'iron chlorosis leaves'),
    ('bortrac-boron', 'بورتراك (بورون للزيتون)', 'Bortrac (boron for olives)', 'بورون سائل بيحسّن عقد الزهر بالزيتون. 1 لتر.', 'Liquid boron that improves olive fruit set. 1 L.', 45, 'olive flowers'),
    ('humic-acid', 'أحماض هيومك', 'Humic acid', 'بيقوّي الجذور وبيحسّن امتصاص السماد. 1 لتر.', 'Strengthens roots and fertilizer uptake. 1 L.', 40, 'humic acid soil'),
    ('osmocote', 'أوزموكوت (سماد بطيء 6 شهور)', 'Osmocote (6-month slow release)', 'حبيبات بتغذّي نباتات القواوير لست شهور. 750 غم.', 'Granules that feed potted plants for six months. 750 g.', 50, 'slow release fertilizer granules'),
]:
    add(fid, 'uf', ar, en, dar, den, price, 40, ['fertilizers'], None, ['nutrients'], 'Fertilizer', q)

out = {
    'companies': COMPANIES,
    'products': [
        {
            'id': r[0], 'company': r[1], 'name_ar': r[2], 'name_en': r[3],
            'desc_ar': r[4], 'desc_en': r[5], 'price': r[6], 'stock': r[7],
            'categories': r[8],
            'care': None if r[9] is None else dict(zip(['light', 'water', 'difficulty', 'pet_safe'], r[9])),
            'treats': r[10], 'badge': r[11], 'photo': r[12],
        }
        for r in P
    ],
}
here = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(here, 'catalog.json'), 'w', encoding='utf-8') as f:
    json.dump(out, f, ensure_ascii=False, indent=1)
print(len(P), 'products')
