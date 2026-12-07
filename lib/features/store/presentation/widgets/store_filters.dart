import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/plant_care.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../application/store_controller.dart';

// Sort, price, light and difficulty filters for the store list.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

String sortName(BuildContext c, StoreSort s) {
  final ar = _ar(c);
  return switch (s) {
    StoreSort.popular => ar ? 'الأكثر شيوعاً' : 'Most popular',
    StoreSort.priceLow => ar ? 'الأرخص أولاً' : 'Lowest price',
    StoreSort.priceHigh => ar ? 'الأغلى أولاً' : 'Highest price',
    StoreSort.newest => ar ? 'الأحدث' : 'Newest',
  };
}

String priceName(BuildContext c, PriceBand p) {
  final ar = _ar(c);
  return switch (p) {
    PriceBand.all => ar ? 'الكل' : 'All',
    PriceBand.under25 => ar ? 'أقل من ₪50' : 'Under ₪50',
    PriceBand.from25to50 => ar ? '₪50 – ₪150' : '₪50 – ₪150',
    PriceBand.over50 => ar ? 'أكثر من ₪150' : 'Over ₪150',
  };
}

/// The four pills above the list; each opens the filter sheet.
class StoreFilterPills extends ConsumerWidget {
  const StoreFilterPills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeControllerProvider);
    final ar = _ar(context);
    final any = ar ? 'أي' : 'Any';
    final pills = <(String, String, bool)>[
      (
        ar ? 'ترتيب' : 'Sort',
        sortName(context, s.sort),
        s.sort != StoreSort.popular
      ),
      (
        ar ? 'السعر' : 'Price',
        priceName(context, s.priceBand),
        s.priceBand != PriceBand.all
      ),
      (
        ar ? 'الإضاءة' : 'Light',
        s.light?.label(context) ?? any,
        s.light != null
      ),
      (
        ar ? 'الصعوبة' : 'Difficulty',
        s.difficulty?.label(context) ?? any,
        s.difficulty != null
      ),
    ];

    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        children: [
          for (final (i, (label, value, on)) in pills.indexed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Material(
                color: on ? SpPal.green.withValues(alpha: 0.12) : SpPal.card,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: Key('filter-pill-$i'),
                  onTap: () => showStoreFilters(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: on ? SpPal.green : kSpLine),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$label: ',
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                        Text(
                          value,
                          style: SpTypography.labelSm.copyWith(
                            color: on ? SpPal.green : SpPal.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.expand_more,
                            size: 14, color: SpPal.muted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (s.hasFilters)
            TextButton.icon(
              key: const Key('filter-clear'),
              onPressed: () =>
                  ref.read(storeControllerProvider.notifier).clearFilters(),
              icon: const Icon(Icons.close, size: 15, color: SpPal.red),
              label: Text(
                ar ? 'مسح' : 'Clear',
                style: SpTypography.labelSm.copyWith(
                  color: SpPal.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bottom sheet with every filter; changes apply at once.
Future<void> showStoreFilters(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeControllerProvider);
    final c = ref.read(storeControllerProvider.notifier);
    final ar = _ar(context);
    final shown = s.visibleProducts.length;

    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            t,
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        );

    Widget chip(String label, bool on, VoidCallback onTap) => ChoiceChip(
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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SpTatreezBand.subtle(cell: 2),
            title(ar ? 'ترتيب' : 'Sort'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final v in StoreSort.values)
                chip(sortName(context, v), s.sort == v, () => c.setSort(v)),
            ]),
            title(ar ? 'السعر' : 'Price'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final v in PriceBand.values)
                chip(priceName(context, v), s.priceBand == v,
                    () => c.setPriceBand(v)),
            ]),
            title(ar ? 'الإضاءة' : 'Light'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              chip(ar ? 'أي' : 'Any', s.light == null, () => c.setLight(null)),
              for (final v in PlantLight.values)
                if (v != PlantLight.unknown)
                  chip(v.label(context), s.light == v, () => c.setLight(v)),
            ]),
            title(ar ? 'الصعوبة' : 'Difficulty'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              chip(ar ? 'أي' : 'Any', s.difficulty == null,
                  () => c.setDifficulty(null)),
              for (final v in PlantDifficulty.values)
                chip(v.label(context), s.difficulty == v,
                    () => c.setDifficulty(v)),
            ]),
            const SizedBox(height: 20),
            Row(
              children: [
                if (s.hasFilters)
                  Expanded(
                    child: SpInkButton(
                      label: ar ? 'مسح الفلاتر' : 'Clear filters',
                      color: SpPal.card,
                      textColor: SpPal.red,
                      expand: true,
                      onPressed: c.clearFilters,
                    ),
                  ),
                if (s.hasFilters) const SizedBox(width: 10),
                Expanded(
                  child: SpInkButton(
                    label: ar ? 'عرض $shown منتج' : 'Show $shown products',
                    expand: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
