import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../application/store_controller.dart';
import 'product_traits.dart';

/// "Suggested from our store": the products an AI answer recommended (the
/// plant doctor, the "Ask" assistant), as cards you can open or add to the
/// cart. Nothing shows when there are none.
class SuggestedProducts extends ConsumerWidget {
  const SuggestedProducts({super.key, required this.ids});

  /// Product ids in the order the answer gave them.
  final List<String> ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final all = ref.watch(storeControllerProvider).products;
    final list = [
      for (final id in ids)
        for (final p in all)
          if (p.id == id && p.approved) p,
    ];
    if (list.isEmpty) return const SizedBox.shrink();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final cureOnly = list.every((p) => p.treats.isNotEmpty);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined,
                  size: 18, color: SpPal.green),
              const SizedBox(width: 6),
              Text(
                cureOnly
                    ? (ar ? 'علاج من متجرنا' : 'Treatment from our store')
                    : (ar ? 'مقترح من متجرنا' : 'Suggested from our store'),
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          for (final p in list) SuggestedProductTile(product: p),
        ],
      ),
    );
  }
}

/// One suggested product: photo, name and price, the seller and what it
/// treats; tap opens it, the cart button adds it.
class SuggestedProductTile extends ConsumerWidget {
  const SuggestedProductTile({super.key, required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final p = product;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        key: Key('suggested-${p.id}'),
        onTap: () => context.push(AppRoutes.product(p.id)),
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.all(10),
          decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
          child: Row(
            children: [
              SpPhoto(asset: p.imageAsset, size: 52),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.name} · ${p.priceLabel}',
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      p.nursery,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                    if (p.treats.isNotEmpty)
                      Text(
                        (ar ? 'يعالج: ' : 'Treats: ') +
                            p.treats
                                .map((c) => plantProblemName(context, c))
                                .join(ar ? '، ' : ', '),
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: Key('suggested-add-${p.id}'),
                tooltip: ar ? 'أضف إلى السلة' : 'Add to cart',
                icon: const Icon(Icons.add_shopping_cart, color: SpPal.red),
                onPressed: () {
                  final added = ref
                      .read(storeControllerProvider.notifier)
                      .addToCart(p.id);
                  spSnack(
                    context,
                    !added
                        ? (ar ? 'لا تتوفر كمية إضافية.' : 'No more in stock.')
                        : ar
                            ? 'تمت إضافة ${p.name} إلى السلة'
                            : '${p.name} added to cart',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
