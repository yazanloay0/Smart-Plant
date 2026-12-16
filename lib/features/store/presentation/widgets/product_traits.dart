import 'package:flutter/material.dart';

import '../../../../core/models/plant_care.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../application/store_controller.dart';

// The part of the product forms (admin and company) that decides where a
// product shows in the store: its categories, and for plants the care facts
// the light and difficulty filters use.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

String storeCategoryName(BuildContext c, StoreCategory cat) {
  final ar = _ar(c);
  return switch (cat) {
    StoreCategory.allPlants => ar ? 'الكل' : 'All',
    StoreCategory.rare => ar ? 'نباتات نادرة' : 'Rare plants',
    StoreCategory.trees => ar ? 'أشجار مثمرة' : 'Fruit trees',
    StoreCategory.seeds => ar ? 'بذور' : 'Seeds',
    StoreCategory.tools => ar ? 'أدوات المزارع' : 'Farm tools',
    StoreCategory.fertilizers => ar ? 'أسمدة' : 'Fertilizers',
    StoreCategory.indoor => ar ? 'داخلي' : 'Indoor',
    StoreCategory.lowLight => ar ? 'ضوء خافت' : 'Low light',
    StoreCategory.petFriendly => ar ? 'آمن للحيوانات' : 'Pet friendly',
    StoreCategory.airPurifying => ar ? 'منقٍّ للهواء' : 'Air purifying',
    StoreCategory.succulents => ar ? 'عصاريات' : 'Succulents',
    StoreCategory.outdoor => ar ? 'خارجي' : 'Outdoor',
    StoreCategory.ceramics => ar ? 'أصص وفخاريات' : 'Pots',
    StoreCategory.treatments => ar ? 'مبيدات وعلاجات' : 'Treatments',
  };
}

String plantProblemName(BuildContext c, PlantProblem p) {
  final ar = _ar(c);
  return switch (p) {
    PlantProblem.fungus => ar ? 'فطريات وبياض' : 'Fungus and mildew',
    PlantProblem.pests => ar ? 'حشرات (من، عنكبوت، بق)' : 'Insects and mites',
    PlantProblem.bacteria => ar ? 'أمراض بكتيرية' : 'Bacterial disease',
    PlantProblem.rot => ar ? 'عفن الجذور' : 'Root rot',
    PlantProblem.nutrients => ar ? 'نقص عناصر واصفرار' : 'Nutrient deficiency',
    PlantProblem.water => ar ? 'عطش أو جفاف' : 'Drought stress',
    PlantProblem.sun => ar ? 'حروق شمس' : 'Sun scorch',
  };
}

/// Categories and care facts, edited together.
class ProductTraitsFields extends StatelessWidget {
  const ProductTraitsFields({
    super.key,
    required this.categories,
    required this.care,
    required this.onCategories,
    required this.onCare,
    this.treats = const {},
    this.onTreats,
  });

  final Set<StoreCategory> categories;
  final ProductCare care;
  final ValueChanged<Set<StoreCategory>> onCategories;
  final ValueChanged<ProductCare> onCare;

  /// For treatments: the problems it helps with (the plant doctor suggests
  /// the product when it finds one of them).
  final Set<PlantProblem> treats;
  final ValueChanged<Set<PlantProblem>>? onTreats;

  @override
  Widget build(BuildContext context) {
    final ar = _ar(context);
    final isPlant = care.isPlant;

    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(
            t,
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        );

    Widget chip(String label, bool on, VoidCallback onTap) => FilterChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          selectedColor: SpPal.green,
          backgroundColor: SpPal.card,
          side: BorderSide(color: on ? SpPal.green : kSpLine),
          labelStyle: SpTypography.labelMd.copyWith(
            color: on ? Colors.white : SpPal.ink,
            fontWeight: FontWeight.w700,
          ),
        );

    ProductCare withCare({
      Object? light = _same,
      int? water,
      Object? difficulty = _same,
      Object? petSafe = _same,
    }) =>
        ProductCare(
          light: identical(light, _same) ? care.light : light as PlantLight?,
          waterEveryDays: water ?? care.waterEveryDays,
          difficulty: identical(difficulty, _same)
              ? care.difficulty
              : difficulty as PlantDifficulty?,
          petSafe: identical(petSafe, _same) ? care.petSafe : petSafe as bool?,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title(ar
            ? 'التصنيفات (مكان الظهور في المتجر)'
            : 'Categories (where it shows)'),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in StoreCategory.values)
              if (c != StoreCategory.allPlants)
                chip(storeCategoryName(context, c), categories.contains(c), () {
                  final next = {...categories};
                  if (!next.remove(c)) next.add(c);
                  onCategories(next);
                }),
          ],
        ),
        if (categories.contains(StoreCategory.treatments) &&
            onTreats != null) ...[
          title(ar
              ? 'يعالج (يقترحه طبيب النباتات لهذه المشكلات)'
              : 'Treats (the plant doctor suggests it for these)'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in PlantProblem.values)
                chip(plantProblemName(context, p), treats.contains(p), () {
                  final next = {...treats};
                  if (!next.remove(p)) next.add(p);
                  onTreats!(next);
                }),
            ],
          ),
        ],
        title(ar ? 'نوع المنتج' : 'Kind of product'),
        Wrap(
          spacing: 6,
          children: [
            chip(ar ? 'نبتة' : 'Plant', isPlant, () {
              if (!isPlant) {
                onCare(withCare(
                  light: PlantLight.indirect,
                  water: 7,
                  difficulty: PlantDifficulty.easy,
                  petSafe: false,
                ));
              }
            }),
            chip(ar ? 'ليس نبتة (أصيص، سماد، بخاخ)' : 'Not a plant (pot, spray)',
                !isPlant, () => onCare(const ProductCare())),
          ],
        ),
        if (isPlant) ...[
          title(ar ? 'الضوء' : 'Light'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final l in PlantLight.values)
                if (l != PlantLight.unknown)
                  chip(l.label(context), care.light == l,
                      () => onCare(withCare(light: l))),
            ],
          ),
          title(ar ? 'الصعوبة' : 'Difficulty'),
          Wrap(
            spacing: 6,
            children: [
              for (final d in PlantDifficulty.values)
                chip(d.label(context), care.difficulty == d,
                    () => onCare(withCare(difficulty: d))),
            ],
          ),
          title(ar
              ? 'الري: كل ${care.waterEveryDays ?? 7} أيام'
              : 'Water every ${care.waterEveryDays ?? 7} days'),
          Slider(
            value: (care.waterEveryDays ?? 7).toDouble().clamp(1, 30),
            min: 1,
            max: 30,
            divisions: 29,
            activeColor: SpPal.green,
            label: '${care.waterEveryDays ?? 7}',
            onChanged: (v) => onCare(withCare(water: v.round())),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: SpPal.green,
            value: care.petSafe ?? false,
            onChanged: (v) => onCare(withCare(petSafe: v ?? false)),
            title: Text(
              ar ? 'آمنة على القطط والكلاب' : 'Safe for cats and dogs',
              style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
            ),
          ),
        ],
      ],
    );
  }
}

const Object _same = Object();
