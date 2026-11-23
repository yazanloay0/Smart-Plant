import 'package:flutter/material.dart';

import '../../core/models/localized_text.dart';
import '../../core/models/plant_care.dart';

/// A plant from Palestine's hills, gardens and kitchens.
class LocalPlant {
  const LocalPlant({
    required this.id,
    required this.name,
    required this.scientific,
    required this.icon,
    required this.about,
    required this.uses,
    required this.howToGrow,
    required this.season,
    required this.light,
    required this.waterEveryDays,
    this.imageAsset,
    this.storeProductId,
  });

  final String id;
  final LocalizedText name;
  final String scientific;
  final IconData icon;
  final LocalizedText about;
  final LocalizedText uses;
  final LocalizedText howToGrow;
  final LocalizedText season;
  final PlantLight light;
  final int waterEveryDays;
  final String? imageAsset;

  /// When the store sells it.
  final String? storeProductId;
}

const List<LocalPlant> kLocalPlants = [
  LocalPlant(
    id: 'olive',
    name: LocalizedText(en: 'Olive', ar: 'الزيتون'),
    scientific: 'Olea europaea',
    icon: Icons.park,
    imageAsset: 'assets/images/olive_2.jpg',
    storeProductId: 'olive-tree',
    light: PlantLight.bright,
    waterEveryDays: 10,
    about: LocalizedText(
      en: 'The tree of our land. Some olive trees in Palestine are over a '
          'thousand years old and still bear fruit every autumn.',
      ar: 'شجرة أرضنا. في زيتونات بفلسطين عمرها أكثر من ألف سنة وبعدها '
          'بتحمل كل خريف.',
    ),
    uses: LocalizedText(
      en: 'Olive oil, pickled olives, olive-wood crafts and soap.',
      ar: 'زيت الزيتون، الزيتون المكبوس، خشب الزيتون للحرف، والصابون.',
    ),
    howToGrow: LocalizedText(
      en: 'Full sun and well-drained soil. Water deeply but rarely; it hates '
          'wet roots. In a pot, use a large clay pot and prune in late winter.',
      ar: 'شمس كاملة وتربة بتصرّف المي منيح. اسقيها بعمق بس على فترات '
          'متباعدة، بتكره الجذور المبلولة. بالأصيص استخدم أصيص فخار كبير '
          'وقلّمها آخر الشتا.',
    ),
    season: LocalizedText(
      en: 'Plant in autumn or early spring. Harvest October to November.',
      ar: 'ازرعها بالخريف أو أول الربيع. القطاف من تشرين الأول لتشرين الثاني.',
    ),
  ),
  LocalPlant(
    id: 'zaatar',
    name: LocalizedText(en: 'Za\'atar (Wild Thyme)', ar: 'الزعتر'),
    scientific: 'Origanum syriacum',
    icon: Icons.grass,
    light: PlantLight.bright,
    waterEveryDays: 5,
    about: LocalizedText(
      en: 'The fragrant herb of Palestinian breakfasts, grown on terraces and '
          'balconies alike.',
      ar: 'العشبة العطرية لفطور كل بيت فلسطيني، بتنزرع بالسناسل وعلى '
          'البلكونات.',
    ),
    uses: LocalizedText(
      en: 'Dried with sumac and sesame for za\'atar mix, fresh in salads, '
          'and as a tea for colds.',
      ar: 'بينشف ويخلط مع السماق والسمسم للزعتر، أخضر بالسلطات، وكشاي '
          'للرشح.',
    ),
    howToGrow: LocalizedText(
      en: 'Sunny spot, light sandy soil. Let the soil dry between waterings '
          'and pick the tips often to keep it bushy.',
      ar: 'مكان مشمس وتربة رملية خفيفة. خلّي التربة تنشف بين السقايات '
          'واقطف الرؤوس دايماً لتضل مليانة.',
    ),
    season: LocalizedText(
      en: 'Sow seeds in March–April; cut before flowering in early summer.',
      ar: 'ازرع البذور بآذار ونيسان، واقطفها قبل ما تزهر أول الصيف.',
    ),
  ),
  LocalPlant(
    id: 'sage',
    name: LocalizedText(en: 'Sage', ar: 'الميرمية'),
    scientific: 'Salvia fruticosa',
    icon: Icons.spa,
    light: PlantLight.bright,
    waterEveryDays: 6,
    about: LocalizedText(
      en: 'Soft grey leaves with a strong scent. No Palestinian tea is '
          'complete without a sprig.',
      ar: 'أوراق رمادية ناعمة بريحة قوية. ما في كاسة شاي فلسطينية بدون '
          'عرق ميرمية.',
    ),
    uses: LocalizedText(
      en: 'Tea for stomach aches, flavouring for meat and soups.',
      ar: 'شاي لوجع البطن، ونكهة للحوم والشوربات.',
    ),
    howToGrow: LocalizedText(
      en: 'Full sun and dry soil. Grows easily from cuttings; trim after '
          'flowering.',
      ar: 'شمس كاملة وتربة ناشفة. بتنزرع بسهولة من العُقل، وقلّمها بعد '
          'ما تزهر.',
    ),
    season: LocalizedText(
      en: 'Plant cuttings in autumn or spring.',
      ar: 'ازرع العُقل بالخريف أو الربيع.',
    ),
  ),
  LocalPlant(
    id: 'mint',
    name: LocalizedText(en: 'Mint', ar: 'النعنع'),
    scientific: 'Mentha spicata',
    icon: Icons.eco,
    light: PlantLight.medium,
    waterEveryDays: 2,
    about: LocalizedText(
      en: 'Fresh and fast growing. A pot by the kitchen door is all you need.',
      ar: 'منعش وسريع النمو. أصيص جنب باب المطبخ بكفّي.',
    ),
    uses: LocalizedText(
      en: 'Tea, tabbouleh, labneh plates and lemonade.',
      ar: 'الشاي، التبولة، صحن اللبنة، والليموناضة.',
    ),
    howToGrow: LocalizedText(
      en: 'Keep the soil moist and give it morning sun. Grow it in its own '
          'pot; it spreads quickly.',
      ar: 'خلّي التربة رطبة وأعطيه شمس الصبح. ازرعه بأصيص لحاله لأنه '
          'بينتشر بسرعة.',
    ),
    season: LocalizedText(
      en: 'Plant in spring; cut often all summer.',
      ar: 'ازرعه بالربيع واقطف منه طول الصيف.',
    ),
  ),
  LocalPlant(
    id: 'lemon',
    name: LocalizedText(en: 'Lemon', ar: 'الليمون'),
    scientific: 'Citrus limon',
    icon: Icons.brightness_5,
    light: PlantLight.bright,
    waterEveryDays: 4,
    about: LocalizedText(
      en: 'Every courtyard in Yafa and Gaza had one. Fragrant blossoms and '
          'fruit almost all year.',
      ar: 'ما كان في حوش بيافا وغزة بدون ليمونة. زهر ريحته حلوة وثمر '
          'تقريباً طول السنة.',
    ),
    uses: LocalizedText(
      en: 'Juice, salad dressings, pickles and blossom water.',
      ar: 'العصير، تتبيلة السلطات، المخللات، وماء الزهر.',
    ),
    howToGrow: LocalizedText(
      en: 'Warm sunny wall, regular water in summer, citrus feed in spring. '
          'Protect from frost.',
      ar: 'حيط دافي ومشمس، سقاية منتظمة بالصيف، وسماد حمضيات بالربيع. '
          'احميها من الصقيع.',
    ),
    season: LocalizedText(
      en: 'Plant in March–April after the cold.',
      ar: 'ازرعها بآذار ونيسان بعد البرد.',
    ),
  ),
  LocalPlant(
    id: 'fig',
    name: LocalizedText(en: 'Fig', ar: 'التين'),
    scientific: 'Ficus carica',
    icon: Icons.forest,
    light: PlantLight.bright,
    waterEveryDays: 7,
    about: LocalizedText(
      en: 'Sweet summer fruit and wide shady leaves. Grows almost anywhere '
          'the sun reaches.',
      ar: 'ثمر صيفي حلو وأوراق عريضة بتعطي فيّ. بيعيش تقريباً بأي مكان '
          'بتوصله الشمس.',
    ),
    uses: LocalizedText(
      en: 'Fresh figs, dried figs (qutain) and fig jam.',
      ar: 'تين طازة، قطين، ومربى تين.',
    ),
    howToGrow: LocalizedText(
      en: 'Full sun, any well-drained soil. Water young trees weekly; older '
          'trees need little.',
      ar: 'شمس كاملة وأي تربة بتصرّف. اسقِ الشجرة الصغيرة كل أسبوع، '
          'والكبيرة بدها قليل.',
    ),
    season: LocalizedText(
      en: 'Plant in winter while dormant. Fruit July to September.',
      ar: 'ازرعه بالشتا وهو نايم. الثمر من تموز لأيلول.',
    ),
  ),
  LocalPlant(
    id: 'grape',
    name: LocalizedText(en: 'Grapevine', ar: 'الدوالي (العنب)'),
    scientific: 'Vitis vinifera',
    icon: Icons.local_florist,
    light: PlantLight.bright,
    waterEveryDays: 7,
    about: LocalizedText(
      en: 'Hebron is famous for its grapes. A vine over the terrace gives '
          'shade, fruit and leaves.',
      ar: 'الخليل مشهورة بعنبها. دالية فوق المصطبة بتعطيك فيّ وعنب وورق.',
    ),
    uses: LocalizedText(
      en: 'Grapes, stuffed vine leaves (warak dawali), raisins and dibs.',
      ar: 'العنب، ورق الدوالي المحشي، الزبيب، والدبس.',
    ),
    howToGrow: LocalizedText(
      en: 'Train it on a frame in full sun. Prune hard in winter and pick '
          'young leaves in spring.',
      ar: 'ربّيها على عريشة بالشمس الكاملة. قلّمها منيح بالشتا واقطف '
          'الورق الصغير بالربيع.',
    ),
    season: LocalizedText(
      en: 'Plant in late winter. Leaves in April–May, grapes August–September.',
      ar: 'ازرعها آخر الشتا. الورق بنيسان وأيار، والعنب بآب وأيلول.',
    ),
  ),
  LocalPlant(
    id: 'jasmine',
    name: LocalizedText(en: 'Arabian Jasmine', ar: 'الفل'),
    scientific: 'Jasminum sambac',
    icon: Icons.filter_vintage,
    light: PlantLight.bright,
    waterEveryDays: 3,
    about: LocalizedText(
      en: 'Small white flowers whose scent fills summer evenings.',
      ar: 'زهور بيضاء صغيرة ريحتها بتعبّي سهرات الصيف.',
    ),
    uses: LocalizedText(
      en: 'Garlands, scenting rooms and tea.',
      ar: 'العقود، تعطير البيت، والشاي.',
    ),
    howToGrow: LocalizedText(
      en: 'Sun with some afternoon shade, moist soil, a support to climb. '
          'Feed in summer.',
      ar: 'شمس مع شوية فيّ العصر، تربة رطبة، وإشي يتسلّق عليه. سمّده '
          'بالصيف.',
    ),
    season: LocalizedText(
      en: 'Plant in spring; flowers from June to October.',
      ar: 'ازرعه بالربيع، وبيزهر من حزيران لتشرين الأول.',
    ),
  ),
];

/// What to plant and a care tip for each month (January = index 0),
/// for the Palestinian / eastern Mediterranean climate.
class SeasonMonth {
  const SeasonMonth({required this.plant, required this.care});

  final LocalizedText plant;
  final LocalizedText care;
}

const List<SeasonMonth> kSeasonalCalendar = [
  SeasonMonth(
    plant: LocalizedText(
      en: 'Fruit trees while dormant: olive, fig, almond. Onions and garlic.',
      ar: 'الأشجار المثمرة وهي نايمة: زيتون، تين، لوز. بصل وثوم.',
    ),
    care: LocalizedText(
      en: 'Bring tender plants inside on frosty nights and water less.',
      ar: 'دخّل النباتات الحساسة بليالي الصقيع وقلّل السقاية.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Grapevines, roses and pomegranates. Start tomato seeds indoors.',
      ar: 'الدوالي والورد والرمان. ابدأ بذور البندورة جوا البيت.',
    ),
    care: LocalizedText(
      en: 'Prune grapevines and roses before the buds open.',
      ar: 'قلّم الدوالي والورد قبل ما تفتح البراعم.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Za\'atar, mint, parsley and lettuce. Lemon trees after the cold.',
      ar: 'زعتر، نعنع، بقدونس وخس. الليمون بعد البرد.',
    ),
    care: LocalizedText(
      en: 'Repot houseplants and give them their first feed of the year.',
      ar: 'غيّر أصص النباتات الداخلية وأعطيها أول سماد بالسنة.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Tomatoes, cucumbers, peppers and basil outside.',
      ar: 'بندورة، خيار، فلفل وريحان برا.',
    ),
    care: LocalizedText(
      en: 'Pick young vine leaves for warak dawali. Watch for aphids.',
      ar: 'اقطف ورق الدوالي الصغير للمحشي. انتبه للمنّ.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Okra, zucchini, watermelon and jasmine.',
      ar: 'بامية، كوسا، بطيخ وفل.',
    ),
    care: LocalizedText(
      en: 'Mulch the soil to keep moisture in before the heat.',
      ar: 'غطّي التربة بالقش لتحفظ الرطوبة قبل الحر.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Heat lovers only: okra, eggplant, sunflowers.',
      ar: 'بس اللي بحب الحر: بامية، باذنجان، دوّار الشمس.',
    ),
    care: LocalizedText(
      en: 'Water early in the morning or after sunset, never at noon.',
      ar: 'اسقِ الصبح بكير أو بعد المغرب، أبداً مش بالظهر.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'A good month to rest. Sow a second round of beans.',
      ar: 'شهر منيح للراحة. ازرع دفعة ثانية فاصوليا.',
    ),
    care: LocalizedText(
      en: 'Shade pots on south-facing balconies; check soil every day.',
      ar: 'ظلّل الأصص بالبلكونات القبلية، وافحص التربة كل يوم.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Start winter vegetables in trays: cabbage, cauliflower.',
      ar: 'ابدأ خضار الشتا بالصواني: ملفوف وزهرة.',
    ),
    care: LocalizedText(
      en: 'Harvest grapes and figs. Keep watering young trees.',
      ar: 'اقطف العنب والتين، وضل اسقِ الأشجار الصغيرة.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Spinach, radish, coriander and broad beans.',
      ar: 'سبانخ، فجل، كزبرة وفول.',
    ),
    care: LocalizedText(
      en: 'Clean up summer beds and add compost.',
      ar: 'نظّف أحواض الصيف وزيد سماد عضوي.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Sage and thyme cuttings, lettuce, and new olive trees.',
      ar: 'عُقل ميرمية وزعتر، خس، وأشجار زيتون جديدة.',
    ),
    care: LocalizedText(
      en: 'Olive harvest season. Lay sheets under the trees and pick by hand.',
      ar: 'موسم قطف الزيتون. افرد الشوادر تحت الشجر واقطف بإيدك.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Garlic, onions, peas and wildflower seeds.',
      ar: 'ثوم، بصل، بازيلاء وبذور الزهور البرية.',
    ),
    care: LocalizedText(
      en: 'Move houseplants away from cold windows; water them less.',
      ar: 'بعّد النباتات الداخلية عن الشبابيك الباردة وقلّل سقايتها.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Bare-root fruit trees and spring bulbs.',
      ar: 'أشجار مثمرة بجذور عارية وأبصال الربيع.',
    ),
    care: LocalizedText(
      en: 'Collect rainwater for your plants; they love it.',
      ar: 'جمّع مي الشتا لنباتاتك، بتحبها كثير.',
    ),
  ),
];
