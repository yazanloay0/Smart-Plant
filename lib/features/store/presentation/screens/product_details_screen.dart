import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/plant_care.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/session_provider.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../ar/application/ar_model_registry.dart';
import '../../../experts/chat_extras.dart';
import '../../../experts/experts_screen.dart';
import '../../application/reviews_controller.dart';
import '../../application/store_controller.dart';
import '../../../../core/widgets/sp_image.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = ref.watch(storeControllerProvider);
    final controller = ref.read(storeControllerProvider.notifier);
    final p = store.productById(widget.productId);

    if (p == null) {
      return SpSubPage(
        title: l10n.store,
        children: [
          SpEmptyState(
            icon: Icons.search_off,
            title: l10n.productNotFound,
            body: '',
          ),
        ],
      );
    }

    final inCart = store.cartQuantities[p.id] ?? 0;
    final wished = store.isWishlisted(p.id);
    final modelAsset = p.modelAsset ?? ArModelRegistry.assetFor(p.id);
    final related = [
      for (final o in store.products)
        if (o.id != p.id &&
            o.categoryTags.intersection(p.categoryTags).isNotEmpty)
          o,
    ].take(6).toList();

    return SpSubPage(
      eyebrow: p.nursery.toUpperCase(),
      title: p.name,
      pattern: SpTatreezPattern.diamond,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const Key('product-wishlist'),
            onPressed: () => controller.toggleWishlist(p.id),
            icon: Icon(
              wished ? Icons.favorite : Icons.favorite_border,
              color: SpPal.red,
            ),
          ),
          IconButton(
            onPressed: () => context.push(AppRoutes.cart),
            icon: Badge(
              isLabelVisible: store.cartItemCount > 0,
              backgroundColor: SpPal.red,
              label: Text('${store.cartItemCount}'),
              child: const Icon(Icons.shopping_bag_outlined, color: SpPal.ink),
            ),
          ),
        ],
      ),
      bottomBar: Row(
        children: [
          SpQuantityStepper(
            value: _quantity,
            min: 1,
            onChanged: (q) => setState(() => _quantity = q),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SpInkButton(
              key: const Key('product-add'),
              label:
                  '${l10n.productAddToCart} · ${formatPrice(p.price * _quantity)}',
              icon: Icons.add_shopping_cart,
              expand: true,
              onPressed: () {
                controller.addToCart(p.id, _quantity);
                spSnack(context, l10n.productAdded(p.name));
                setState(() => _quantity = 1);
              },
            ),
          ),
        ],
      ),
      children: [
        // Big arched photo, like a window in an old stone house.
        AspectRatio(
          aspectRatio: 1.1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipPath(
                clipper: SpArchClipper(),
                child: spImage(
                  p.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: SpPal.stone),
                ),
              ),
              CustomPaint(painter: SpArchBorderPainter()),
              if (p.discountLabel != null)
                PositionedDirectional(
                  bottom: 12,
                  start: 12,
                  child: SpInkChip(
                    label: p.discountLabel!,
                    color: SpPal.red,
                    textColor: Colors.white,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              p.priceLabel,
              style: SpTypography.headlineLg.copyWith(
                color: SpPal.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 10),
            if (p.oldPriceLabel != null)
              Text(
                p.oldPriceLabel!,
                style: SpTypography.bodyLg.copyWith(
                  color: SpPal.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            const Spacer(),
            const Icon(Icons.star_rounded, color: SpPal.amber, size: 20),
            const SizedBox(width: 4),
            Text(
              '${p.rating} · ${l10n.productReviews(p.reviewCount)}',
              style: SpTypography.labelMd.copyWith(color: SpPal.ink),
            ),
          ],
        ),
        if (inCart > 0) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SpInkChip(
              icon: Icons.shopping_bag,
              label: l10n.productInCart(inCart),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SpSectionTitle(title: l10n.productAbout, icon: Icons.info_outline),
        const SizedBox(height: 8),
        Text(
          p.description.of(context),
          style: SpTypography.bodyLg.copyWith(color: SpPal.ink, height: 1.6),
        ),
        if (p.isPlant) ...[
          const SizedBox(height: 20),
          SpSectionTitle(title: l10n.productCare, icon: Icons.spa_outlined),
          const SizedBox(height: 10),
          _CareGrid(product: p),
        ],
        if (modelAsset != null) ...[
          const SizedBox(height: 16),
          SpInkButton(
            label: l10n.productViewInSpace,
            icon: Icons.view_in_ar,
            color: SpPal.card,
            textColor: SpPal.green,
            expand: true,
            onPressed: () => context.push(
              Uri(
                path: AppRoutes.arPreview,
                queryParameters: {
                  'model': modelAsset,
                  'title': p.name,
                  'image': p.imageAsset,
                },
              ).toString(),
            ),
          ),
        ],
        const SizedBox(height: 24),
        _ProductReviews(product: p),
        if (related.isNotEmpty) ...[
          const SizedBox(height: 24),
          SpSectionTitle(
            title: l10n.productYouMayLike,
            icon: Icons.local_florist_outlined,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: related.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _MiniProduct(product: related[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _CareGrid extends StatelessWidget {
  const _CareGrid({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (
        Icons.wb_sunny,
        SpPal.amber,
        l10n.productLight,
        product.light!.label(context)
      ),
      (
        Icons.water_drop,
        SpPal.green,
        l10n.productWater,
        l10n.productWaterEvery(product.waterEveryDays ?? 7)
      ),
      (
        Icons.spa,
        SpPal.green,
        l10n.productDifficulty,
        product.difficulty?.label(context) ?? '-'
      ),
      (
        Icons.pets,
        product.petSafe == true ? SpPal.green : SpPal.red,
        l10n.productPets,
        product.petSafe == true ? l10n.productPetSafe : l10n.productPetToxic
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (icon, color, label, value) in items)
              Container(
                width: w,
                padding: const EdgeInsets.all(12),
                decoration: spInkCard(radius: 10, width: 1.2),
                child: Row(
                  children: [
                    SpIconBadge(icon: icon, color: color, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.muted,
                            ),
                          ),
                          Text(
                            value,
                            style: SpTypography.labelLg.copyWith(
                              color: SpPal.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MiniProduct extends StatelessWidget {
  const _MiniProduct({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.pushReplacement(AppRoutes.product(product.id)),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        width: 132,
        decoration: spInkCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(10)),
                child: spImage(
                  product.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: SpPal.stone),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    product.priceLabel,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.green,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Customer reviews; only people who received the product can add one.
class _ProductReviews extends ConsumerWidget {
  const _ProductReviews({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final reviews = [
      for (final r in ref.watch(reviewsProvider))
        if (r.productId == product.id) r,
    ];
    final canReview = ref.watch(canReviewProvider(product.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: l10n.reviewsTitle,
          icon: Icons.star_outline_rounded,
          trailing: canReview
              ? TextButton(
                  key: const Key('product-write-review'),
                  onPressed: () => showReviewSheet(
                    context,
                    title: l10n.reviewWriteFor(product.name),
                    onSubmit: (stars, text) {
                      ref.read(reviewsProvider.notifier).add(
                            ProductReview(
                              productId: product.id,
                              author: ref.read(sessionProvider).name,
                              stars: stars,
                              text: text,
                              date: DateTime.now(),
                            ),
                          );
                      spSnack(context, l10n.reviewThanks);
                    },
                  ),
                  child: Text(
                    l10n.reviewWrite,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          Text(
            l10n.reviewsNone,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          for (final r in reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReviewTile(
                author: r.author,
                stars: r.stars,
                text: r.text,
                date: r.date,
              ),
            ),
        if (!canReview)
          Text(
            l10n.reviewOnlyBuyers,
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
      ],
    );
  }
}
