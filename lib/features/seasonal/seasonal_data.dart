import '../../core/models/localized_text.dart';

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
      ar: 'الأشجار المثمرة في فترة السكون: زيتون، تين، لوز. بصل وثوم.',
    ),
    care: LocalizedText(
      en: 'Bring tender plants inside on frosty nights and water less.',
      ar: 'أدخل النباتات الحساسة إلى الداخل في ليالي الصقيع وقلّل الري.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Grapevines, roses and pomegranates. Start tomato seeds indoors.',
      ar: 'العنب والورد والرمان. ابدأ بزراعة بذور الطماطم داخل المنزل.',
    ),
    care: LocalizedText(
      en: 'Prune grapevines and roses before the buds open.',
      ar: 'قلّم العنب والورد قبل تفتّح البراعم.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Za\'atar, mint, parsley and lettuce. Lemon trees after the cold.',
      ar: 'زعتر، نعناع، بقدونس وخس. الليمون بعد انتهاء البرد.',
    ),
    care: LocalizedText(
      en: 'Repot houseplants and give them their first feed of the year.',
      ar: 'غيّر أصص النباتات الداخلية وأضف أول سماد في السنة.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Tomatoes, cucumbers, peppers and basil outside.',
      ar: 'طماطم، خيار، فلفل وريحان في الحديقة.',
    ),
    care: LocalizedText(
      en: 'Pick young vine leaves for warak dawali. Watch for aphids.',
      ar: 'اقطف أوراق العنب الصغيرة للمحاشي، وانتبه لحشرة المنّ.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Okra, zucchini, watermelon and jasmine.',
      ar: 'بامية، كوسا، بطيخ وفل.',
    ),
    care: LocalizedText(
      en: 'Mulch the soil to keep moisture in before the heat.',
      ar: 'غطِّ التربة بالقش للحفاظ على الرطوبة قبل الحر.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Heat lovers only: okra, eggplant, sunflowers.',
      ar: 'النباتات المحبة للحرارة فقط: بامية، باذنجان، دوّار الشمس.',
    ),
    care: LocalizedText(
      en: 'Water early in the morning or after sunset, never at noon.',
      ar: 'اروِ في الصباح الباكر أو بعد المغرب، وتجنّب الري وقت الظهيرة.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'A good month to rest. Sow a second round of beans.',
      ar: 'شهر مناسب للراحة. ازرع دفعة ثانية من الفاصولياء.',
    ),
    care: LocalizedText(
      en: 'Shade pots on south-facing balconies; check soil every day.',
      ar: 'ظلّل الأصص في الشرفات الجنوبية، وافحص التربة يومياً.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Start winter vegetables in trays: cabbage, cauliflower.',
      ar: 'ابدأ زراعة خضار الشتاء في الصواني: ملفوف وقرنبيط.',
    ),
    care: LocalizedText(
      en: 'Harvest grapes and figs. Keep watering young trees.',
      ar: 'اقطف العنب والتين، واستمر في ري الأشجار الصغيرة.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Spinach, radish, coriander and broad beans.',
      ar: 'سبانخ، فجل، كزبرة وفول.',
    ),
    care: LocalizedText(
      en: 'Clean up summer beds and add compost.',
      ar: 'نظّف أحواض الصيف وأضف سماداً عضوياً.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Sage and thyme cuttings, lettuce, and new olive trees.',
      ar: 'عُقل ميرمية وزعتر، خس، وأشجار زيتون جديدة.',
    ),
    care: LocalizedText(
      en: 'Olive harvest season. Lay sheets under the trees and pick by hand.',
      ar: 'موسم قطف الزيتون. افرد الأغطية تحت الأشجار واقطف يدوياً.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Garlic, onions, peas and wildflower seeds.',
      ar: 'ثوم، بصل، بازيلاء وبذور الزهور البرية.',
    ),
    care: LocalizedText(
      en: 'Move houseplants away from cold windows; water them less.',
      ar: 'أبعد النباتات الداخلية عن النوافذ الباردة وقلّل ريّها.',
    ),
  ),
  SeasonMonth(
    plant: LocalizedText(
      en: 'Bare-root fruit trees and spring bulbs.',
      ar: 'أشجار مثمرة بجذور عارية وأبصال الربيع.',
    ),
    care: LocalizedText(
      en: 'Collect rainwater for your plants; they love it.',
      ar: 'اجمع مياه الأمطار لريّ نباتاتك.',
    ),
  ),
];
