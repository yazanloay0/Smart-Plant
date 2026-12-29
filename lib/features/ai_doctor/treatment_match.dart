import '../store/application/store_controller.dart';
import 'ai_doctor_controller.dart';

const Map<PlantProblem, List<String>> _kWords = {
  PlantProblem.fungus: [
    'fung',
    'mildew',
    'mold',
    'mould',
    'rust',
    'blight',
    'leaf spot',
    'anthracnose',
    'botrytis',
    'phytophthora',
    'pythium',
    'oomycet',
    'alternaria',
    'fusarium',
    'septoria',
    'cercospora',
    'sooty',
    'copper',
    'sulfur',
    'sulphur',
  ],
  PlantProblem.pests: [
    'insect',
    'aphid',
    'mite',
    'mealybug',
    'mealy bug',
    'scale',
    'thrip',
    'whitefl',
    'white fl',
    'caterpillar',
    'larva',
    'beetle',
    'pest',
    'animalia',
    'arthropod',
    'spider',
    'gnat',
    'leafminer',
    'neem',
    'insecticid',
  ],
  PlantProblem.bacteria: [
    'bacteri',
    'pseudomonas',
    'xanthomonas',
    'erwinia',
    'agrobacter',
  ],
  PlantProblem.rot: [
    'root rot',
    'water excess',
    'overwater',
    'over-water',
    'waterlog',
    'uneven watering',
    'too much water',
    'rot',
  ],
  PlantProblem.nutrients: [
    'nutrient',
    'deficien',
    'chlorosis',
    'nitrogen',
    'iron',
    'potassium',
    'magnesium',
    'phosphorus',
    'yellowing',
    'fertiliz',
    'fertilis',
  ],
  PlantProblem.water: [
    'water deficiency',
    'drought',
    'dehydrat',
    'underwater',
    'dry plant',
    'wilting',
  ],
  PlantProblem.sun: [
    'light excess',
    'sunburn',
    'sun scorch',
    'scorch',
    'sun damage',
  ],
};

const Set<String> _kWholeWords = {
  'rot',
  'iron',
  'scale',
  'mite',
  'rust',
  'mold',
  'pest'
};

final Map<String, RegExp> _patterns = {};

RegExp _pattern(String w) => _patterns.putIfAbsent(
      w,
      () => RegExp(
        _kWholeWords.contains(w) ? r'\b' '${w}s?' r'\b' : r'\b' '$w',
      ),
    );

Map<PlantProblem, double> problemsIn(PlantDiagnosis d) {
  final found = <PlantProblem, double>{};
  for (final disease in d.diseases) {
    final text = [
      disease.name,
      disease.description ?? '',
      ...disease.biological,
      ...disease.chemical,
    ].join(' ').toLowerCase();
    final weight = disease.probability ?? 0.5;
    for (final entry in _kWords.entries) {
      if (entry.value.any((w) => _pattern(w).hasMatch(text))) {
        found[entry.key] = (found[entry.key] ?? 0) + weight;
      }
    }
  }
  return found;
}

List<({StoreProduct product, Set<PlantProblem> covers})> suggestTreatments(
  PlantDiagnosis d,
  List<StoreProduct> products, {
  int max = 2,
}) {
  final problems = problemsIn(d);
  if (problems.isEmpty) return const [];
  final scored =
      <({StoreProduct product, Set<PlantProblem> covers, double score})>[];
  for (final p in products) {
    if (!p.approved || p.stock <= 0 || p.treats.isEmpty) continue;
    final covers = p.treats.intersection(problems.keys.toSet());
    if (covers.isEmpty) continue;
    final score = covers.fold(0.0, (s, c) => s + problems[c]!);
    scored.add((product: p, covers: covers, score: score));
  }
  scored.sort((a, b) {
    final s = b.score.compareTo(a.score);
    return s != 0 ? s : a.product.price.compareTo(b.product.price);
  });
  return [
    for (final x in scored.take(max)) (product: x.product, covers: x.covers),
  ];
}
