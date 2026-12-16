import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/plant_care.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_image.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../ar/application/ar_model_registry.dart';
import '../../application/reviews_controller.dart';
import '../../application/store_controller.dart';
import '../widgets/product_reviews.dart';
import '../widgets/product_questions.dart';
import '../widgets/product_traits.dart';
import '../../../orders/cart_screen.dart';

bool _isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _isAr(c) ? ar : en;

/// Products that go with [p]: the same kinds first (shared categories),
/// then the same company, and for a plant its pots and treatments. Only
/// what can be bought now.
List<StoreProduct> relatedProducts(StoreProduct p, List<StoreProduct> all) {
  final tags = {...p.categoryTags}..remove(StoreCategory.allPlants);
  int score(StoreProduct o) {
    var s = 2 * o.categoryTags.intersection(tags).length;
    if (o.nursery == p.nursery) s += 1;
    if (p.isPlant &&
        (o.categoryTags.contains(StoreCategory.ceramics) ||
            o.categoryTags.contains(StoreCategory.treatments))) {
      s += 1;
    }
    return s;
  }

  final scored = [
    for (final o in all)
      if (o.id != p.id && o.approved && o.stock > 0 && score(o) > 0)
        (o, score(o)),
  ]..sort((a, b) {
      final r = b.$2.compareTo(a.$2);
      return r != 0 ? r : b.$1.rating.compareTo(a.$1.rating);
    });
  return [for (final (o, _) in scored) o];
}

/// One product: photo and buying on top (side by side on wide screens),
/// then what it is, how to care for it, ratings and comments, and related
/// products.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _quantity = 1;

  /// The size picked (products with sizes); the first in stock until then.
  String? _variantId;

  ProductVariant? _variantOf(StoreProduct p) =>
      p.variantById(_variantId) ?? p.defaultVariant;

  void _add(StoreProduct p) {
    final l10n = AppLocalizations.of(context)!;
    final added = ref
        .read(storeControllerProvider.notifier)
        .addToCart(p.id, _quantity, _variantOf(p)?.id);
    spSnack(
      context,
      added
          ? l10n.productAdded(p.name)
          : _t(context, 'No more in stock: all of it is in your cart.',
              'لا تتوفر كمية إضافية، فالكمية المتاحة كلها في سلتك.'),
    );
    setState(() => _quantity = 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = ref.watch(storeControllerProvider);
    final p = store.productById(widget.productId);

    // Opened straight from a link: wait for the store to load first.
    if (p == null && !ref.read(storeControllerProvider.notifier).fromServer) {
      return const Scaffold(
        backgroundColor: SpPal.paper,
        body: Center(child: CircularProgressIndicator(color: SpPal.green)),
      );
    }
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

    final related = relatedProducts(p, store.products);

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 900;

        final buy = _BuyBox(
          product: p,
          variant: _variantOf(p),
          onVariant: (v) => setState(() {
            _variantId = v.id;
            _quantity = 1;
          }),
          quantity: _quantity,
          onQuantity: (q) => setState(() => _quantity = q),
          onAdd: () => _add(p),
        );

        final details = [
          _Section(
            title: l10n.productAbout,
            child: Text(
              p.description.of(context),
              style: SpTypography.bodyLg.copyWith(
                color: SpPal.ink,
                height: 1.7,
              ),
            ),
          ),
          if (p.isPlant)
            _Section(title: l10n.productCare, child: _CareGrid(product: p)),
          if (p.treats.isNotEmpty)
            _Section(
              title: _t(context, 'Helps with', 'يعالج'),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in p.treats)
                    SpInkChip(
                      icon: Icons.healing_outlined,
                      iconColor: SpPal.red,
                      label: plantProblemName(context, t),
                    ),
                ],
              ),
            ),
          _Section(child: ProductReviewsSection(product: p)),
          _Section(
            title: _t(context, 'Questions & answers', 'أسئلة وأجوبة'),
            child: ProductQuestionsSection(
              productId: p.id,
              sellerName: p.nursery,
            ),
          ),
          if (related.isNotEmpty)
            _Section(
              title: _t(context, 'Related products', 'منتجات ذات صلة'),
              child: _RelatedGrid(
                products: related.take(8).toList(),
              ),
            ),
        ];

        return Scaffold(
          backgroundColor: SpPal.paper,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _TopBar(product: p),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 32 : 16,
                      16,
                      wide ? 32 : 16,
                      wide ? 48 : 24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _Photo(product: p, height: 480),
                                  ),
                                  const SizedBox(width: 32),
                                  Expanded(
                                    flex: 6,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _Info(
                                            product: p, variant: _variantOf(p)),
                                        const SizedBox(height: 20),
                                        buy,
                                        const SizedBox(height: 16),
                                        const _Perks(),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              _Photo(product: p, height: 320),
                              const SizedBox(height: 16),
                              _Info(product: p, variant: _variantOf(p)),
                              const SizedBox(height: 14),
                              const _Perks(),
                            ],
                            const SizedBox(height: 8),
                            if (wide)
                              Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 860),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: details,
                                  ),
                                ),
                              )
                            else
                              ...details,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : Container(
                  decoration: const BoxDecoration(
                    color: SpPal.card,
                    border: Border(top: BorderSide(color: kSpLine)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: buy,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

/// Back, the product name once it matters, favourite and cart.
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeControllerProvider);
    final wished = store.isWishlisted(product.id);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(
        color: SpPal.paper,
        border: Border(bottom: BorderSide(color: kSpLine)),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('product-back'),
            tooltip: _t(context, 'Back', 'رجوع'),
            onPressed: () => spPopOrHome(context),
            icon: const Icon(Icons.arrow_back, color: SpPal.ink),
          ),
          Expanded(
            child: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            key: const Key('product-wishlist'),
            tooltip: _t(context, 'Favourite', 'المفضلة'),
            onPressed: () => ref
                .read(storeControllerProvider.notifier)
                .toggleWishlist(product.id),
            icon: Icon(
              wished ? Icons.favorite : Icons.favorite_border,
              color: SpPal.red,
            ),
          ),
          // The app's top bar above already has the cart.
          if (!SpShellBarScope.of(context))
            IconButton(
              key: const Key('product-cart'),
              tooltip: _t(context, 'Cart', 'السلة'),
              onPressed: () => showCartPopover(context),
              icon: Badge(
                isLabelVisible: store.cartItemCount > 0,
                backgroundColor: SpPal.red,
                label: Text('${store.cartItemCount}'),
                child:
                    const Icon(Icons.shopping_bag_outlined, color: SpPal.ink),
              ),
            ),
        ],
      ),
    );
  }
}

/// The photo in a rounded frame, with the discount and "see it at home".
class _Photo extends StatelessWidget {
  const _Photo({required this.product, required this.height});

  final StoreProduct product;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final modelAsset = p.modelAsset ?? ArModelRegistry.assetFor(p.id);
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: SpPal.stone,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kSpLine),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          spImage(
            p.imageAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.local_florist_outlined,
              size: 64,
              color: SpPal.muted,
            ),
          ),
          if (p.stock <= 0)
            Container(
              color: Colors.black.withValues(alpha: 0.35),
              alignment: Alignment.center,
              child: SpInkChip(
                label: _t(context, 'Out of stock', 'نفد من المخزون'),
                color: SpPal.red,
                textColor: Colors.white,
              ),
            ),
          if (p.discountLabel != null)
            PositionedDirectional(
              top: 12,
              start: 12,
              child: SpInkChip(
                label: p.discountLabel!,
                color: SpPal.red,
                textColor: Colors.white,
              ),
            ),
          if (modelAsset != null)
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: Material(
                color: SpPal.card,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: const Key('product-ar'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => context.push(
                    Uri(
                      path: AppRoutes.arPreview,
                      queryParameters: {
                        'model': modelAsset,
                        'title': p.name,
                        'image': p.imageAsset,
                      },
                    ).toString(),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.view_in_ar,
                            size: 18, color: SpPal.green),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(context)!.productViewInSpace,
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.green,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kinds, name, seller, rating, price and stock.
class _Info extends ConsumerWidget {
  const _Info({required this.product, this.variant});

  final StoreProduct product;

  /// The size picked: its price shows instead of the product's.
  final ProductVariant? variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = product;
    final inCart = ref.watch(storeControllerProvider).inCart(p.id);
    final tags = [
      for (final t in p.categoryTags)
        if (t != StoreCategory.allPlants) t,
    ];
    final (stockColor, stockText) = p.stock <= 0
        ? (SpPal.red, _t(context, 'Out of stock', 'نفد من المخزون'))
        : p.stock <= 5
            ? (
                SpPal.amber,
                _t(context, 'Only ${p.stock} left', 'متبقٍ ${p.stock} فقط'),
              )
            : (SpPal.green, _t(context, 'In stock', 'متوفر'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tags.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in tags.take(3))
                SpInkChip(label: storeCategoryName(context, t)),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Text(
          p.name,
          style: SpTypography.headlineLgMobile.copyWith(
            color: SpPal.ink,
            fontSize: 28,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        // Who sells it: tap to open the company's page.
        InkWell(
          key: const Key('product-seller'),
          borderRadius: BorderRadius.circular(30),
          onTap: p.companyId == null
              ? null
              : () => context.push(AppRoutes.company(p.companyId!)),
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
            decoration: spInkCard(radius: 30),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: kSpLine),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: p.companyLogo != null
                      ? spImage(p.companyLogo!, fit: BoxFit.cover)
                      : const Icon(Icons.storefront_outlined,
                          color: SpPal.green),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t(context, 'Sold by', 'البائع'),
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted),
                      ),
                      Text(
                        p.nursery,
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
        ),
        const SizedBox(height: 10),
        ProductRatingLine(productId: p.id),
        const SizedBox(height: 14),
        const SpTatreezBand.subtle(),
        const SizedBox(height: 14),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Text(
              variant == null ? p.priceLabel : formatPrice(variant!.price),
              style: SpTypography.headlineLg.copyWith(
                color: SpPal.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (variant != null &&
                variant!.basePrice != null &&
                variant!.basePrice! > variant!.price)
              Text(
                formatPrice(variant!.basePrice!),
                style: SpTypography.bodyLg.copyWith(
                  color: SpPal.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              )
            else if (variant == null && p.oldPriceLabel != null)
              Text(
                p.oldPriceLabel!,
                style: SpTypography.bodyLg.copyWith(
                  color: SpPal.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            SpInkChip(
              icon: Icons.circle,
              iconColor: stockColor,
              label: stockText,
            ),
            if (inCart > 0)
              SpInkChip(
                icon: Icons.shopping_bag,
                label: l10n.productInCart(inCart),
              ),
          ],
        ),
      ],
    );
  }
}

/// Quantity and "Add to cart" (the bottom bar on phones).
class _BuyBox extends StatelessWidget {
  const _BuyBox({
    required this.product,
    required this.quantity,
    required this.onQuantity,
    required this.onAdd,
    this.variant,
    this.onVariant,
  });

  final StoreProduct product;

  /// The size chosen, for products with sizes.
  final ProductVariant? variant;
  final ValueChanged<ProductVariant>? onVariant;
  final int quantity;
  final ValueChanged<int> onQuantity;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = product;
    final v = variant;
    final stock = v?.stock ?? p.stock;
    final price = v?.price ?? p.price;
    final buy = _buyRow(context, l10n, stock, price);
    if (!p.hasVariants) return buy;
    return Column(
      // On phones it sits in the bottom bar: only as tall as it needs.
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(context, 'Size', 'الحجم / الوزن'),
          style: SpTypography.labelMd.copyWith(
            color: SpPal.muted,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in p.variants)
              _SizePill(
                key: Key('product-size-${o.id}'),
                variant: o,
                selected: o.id == v?.id,
                onTap: o.stock > 0 ? () => onVariant?.call(o) : null,
              ),
          ],
        ),
        const SizedBox(height: 14),
        buy,
      ],
    );
  }

  Widget _buyRow(
    BuildContext context,
    AppLocalizations l10n,
    int stock,
    double price,
  ) {
    if (stock <= 0) {
      return SpInkButton(
        label: _t(context, 'Out of stock', 'نفد من المخزون'),
        icon: Icons.remove_shopping_cart_outlined,
        color: SpPal.stone,
        textColor: SpPal.muted,
        expand: true,
        onPressed: null,
      );
    }
    return Row(
      children: [
        SpQuantityStepper(
          value: quantity,
          min: 1,
          onChanged: (q) => onQuantity(q.clamp(1, stock)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SpInkButton(
            key: const Key('product-add'),
            label:
                '${l10n.productAddToCart} · ${formatPrice(price * quantity)}',
            icon: Icons.add_shopping_cart,
            expand: true,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}

/// One size to pick: its name and price (greyed out when sold out).
class _SizePill extends StatelessWidget {
  const _SizePill({
    super.key,
    required this.variant,
    required this.selected,
    this.onTap,
  });

  final ProductVariant variant;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final out = variant.stock <= 0;
    final fg = selected ? Colors.white : (out ? SpPal.muted : SpPal.ink);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? SpPal.green : SpPal.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? SpPal.green : SpPal.ink.withValues(alpha: 0.18),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              variant.label,
              style: SpTypography.labelLg.copyWith(
                color: fg,
                fontWeight: FontWeight.w900,
                decoration: out ? TextDecoration.lineThrough : null,
              ),
            ),
            Text(
              out ? _t(context, 'Sold out', 'منتهٍ') : formatPrice(variant.price),
              style: SpTypography.labelSm.copyWith(
                color: selected ? Colors.white70 : SpPal.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How buying works, in two lines.
class _Perks extends StatelessWidget {
  const _Perks();

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Icon(icon, size: 18, color: SpPal.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: spInkCard(color: SpPal.card),
      child: Column(
        children: [
          line(
            Icons.local_shipping_outlined,
            _t(context, 'Delivered to the cities of the West Bank',
                'توصيل لجميع مدن الضفة الغربية'),
          ),
          line(
            Icons.payments_outlined,
            _t(context, 'Pay cash on delivery, or by card',
                'الدفع نقداً أو بالبطاقة عند الاستلام'),
          ),
        ],
      ),
    );
  }
}

/// A titled block under the photo, with a hairline above it.
class _Section extends StatelessWidget {
  const _Section({required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: SpTypography.titleMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: SpPal.red,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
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
        SpPal.indigo,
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
        final perRow = c.maxWidth >= 640 ? 4 : 2;
        final w = (c.maxWidth - (perRow - 1) * 10) / perRow;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (icon, color, label, value) in items)
              Container(
                width: w,
                padding: const EdgeInsets.all(12),
                decoration: spInkCard(),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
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

/// Related products: one row that scrolls sideways on phones (small cards),
/// a grid of 4 per row on wide screens.
class _RelatedGrid extends StatelessWidget {
  const _RelatedGrid({required this.products});

  final List<StoreProduct> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 640) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, p) in products.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    SizedBox(width: 140, child: _RelatedCard(product: p)),
                  ],
                ],
              ),
            ),
          );
        }
        const perRow = 4;
        final w = (c.maxWidth - (perRow - 1) * 12) / perRow;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final p in products)
              SizedBox(width: w, child: _RelatedCard(product: p)),
          ],
        );
      },
    );
  }
}

class _RelatedCard extends ConsumerWidget {
  const _RelatedCard({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = product;
    final rating = ref.watch(productRatingProvider(p.id));
    return InkWell(
      key: Key('related-${p.id}'),
      onTap: () => context.pushReplacement(AppRoutes.product(p.id)),
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: spInkCard(radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(13)),
              child: AspectRatio(
                aspectRatio: 1,
                child: ColoredBox(
                  color: SpPal.stone,
                  child: spImage(
                    p.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.local_florist_outlined,
                      color: SpPal.muted,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (rating.count > 0)
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: SpPal.amber),
                        const SizedBox(width: 2),
                        Text(
                          '${rating.average.toStringAsFixed(1)} (${rating.count})',
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                      ],
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.priceLabel,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.green,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        key: Key('related-add-${p.id}'),
                        tooltip: l10n.productAddToCart,
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final added = ref
                              .read(storeControllerProvider.notifier)
                              .addToCart(p.id);
                          spSnack(
                            context,
                            added
                                ? l10n.productAdded(p.name)
                                : _t(context, 'No more in stock.',
                                    'لا تتوفر كمية إضافية في المخزون.'),
                          );
                        },
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          size: 20,
                          color: SpPal.green,
                        ),
                      ),
                    ],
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
