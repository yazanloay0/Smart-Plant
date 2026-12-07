import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/quick_panels.dart';
import '../store/application/store_controller.dart';
import 'application/coupons.dart';
import '../../core/widgets/sp_motion.dart';

bool _isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _isAr(c) ? ar : en;

String _price(double v) => formatPrice(v).replaceAll('.00', '');

/// When an offer needs something: "on orders over $60", "first order only".
String offerCondition(BuildContext context, Coupon c) {
  final parts = [
    if (c.minSubtotal > 0)
      _t(context, 'orders over ${_price(c.minSubtotal)}',
          'على الطلبات التي تزيد على ${_price(c.minSubtotal)}')
    else
      _t(context, 'any order', 'على جميع الطلبات'),
    if (c.firstOrderOnly) _t(context, 'your first order', 'للطلب الأول فقط'),
  ];
  return parts.join(' · ');
}

String _until(BuildContext context, DateTime d) =>
    _t(context, 'until ', 'حتى ') +
    MaterialLocalizations.of(context).formatMediumDate(d);

/// In the cart: the offer the cart already gets, or how much more gets a
/// better one. Offers apply on their own; there is no code to type.
class CartOfferBox extends ConsumerWidget {
  const CartOfferBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtotal = ref.watch(storeControllerProvider).cartTotal;
    final offer = ref.watch(cartOfferProvider);
    final next = ref.watch(nextOfferProvider);
    if (offer == null && next == null) return const SizedBox.shrink();

    Widget box({
      required Color bg,
      required IconData icon,
      required Color color,
      required String title,
      required String body,
    }) =>
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kSpLine),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      body,
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (offer != null)
          box(
            bg: const Color(0xFFE6EFE3),
            icon: Icons.check_circle,
            color: SpPal.green,
            title: offer.title.of(context),
            body: _t(
              context,
              'Applied on its own: you save ${formatPrice(offer.discountOn(subtotal))}',
              'طُبّق تلقائياً: وفّرت ${formatPrice(offer.discountOn(subtotal))}',
            ),
          ),
        if (next != null)
          box(
            bg: const Color(0xFFFBF0DC),
            icon: Icons.add_shopping_cart,
            color: SpPal.amber,
            title: _t(
              context,
              'Add ${formatPrice(next.missing)} more',
              'أضف ${formatPrice(next.missing)} إلى سلتك',
            ),
            body: _t(
              context,
              'and get: ${next.offer.title.of(context)}',
              'لتحصل على: ${next.offer.title.of(context)}',
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            key: const Key('cart-see-offers'),
            onPressed: () => showOffers(context),
            child: Text(
              AppLocalizations.of(context)!.offersSee,
              style: SpTypography.labelMd.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The offers: products on sale, and the cart offers that apply on their
/// own (with where this cart stands for each).
class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final offers = ref.watch(myOffersProvider);
    final applied = ref.watch(cartOfferProvider);
    final subtotal = ref.watch(storeControllerProvider).cartTotal;
    double off(StoreProduct p) => (p.oldPrice! - p.price) / p.oldPrice!;
    final sale = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved &&
            p.stock > 0 &&
            p.oldPrice != null &&
            p.oldPrice! > p.price)
          p,
    ]..sort((a, b) => off(b).compareTo(off(a)));

    Widget heading(String title, String sub) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                sub,
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        );

    return SpSubPage(
      title: l10n.offersTitle,
      pattern: SpTatreezPattern.diamond,
      children: [
        heading(
          _t(context, 'Cart offers', 'عروض على السلة'),
          _t(context, 'They apply on their own at checkout. No codes.',
              'تُطبَّق تلقائياً عند بلوغ سلتك الحد المطلوب، دون رمز.'),
        ),
        if (offers.isEmpty)
          Text(
            _t(context, 'No cart offers right now.',
                'لا توجد عروض على السلة حالياً.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final c in offers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OfferCard(
              offer: c,
              applied: applied?.code == c.code,
              missing: c.minSubtotal > subtotal && subtotal > 0
                  ? c.minSubtotal - subtotal
                  : null,
            ),
          ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: spInkCard(color: SpPal.stone),
          child: Row(
            children: [
              const Icon(Icons.local_shipping_outlined,
                  size: 18, color: SpPal.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _t(
                      context,
                      'Free delivery on orders over ${_price(kFreeDeliveryFrom)}',
                      'التوصيل مجاني للطلبات التي تزيد على ${_price(kFreeDeliveryFrom)}'),
                  style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        heading(
          _t(context, 'On sale', 'منتجات عليها خصم'),
          _t(context, 'The price is already lowered.',
              'السعر مخفّض مسبقاً، دون أي إجراء منك.'),
        ),
        if (sale.isEmpty)
          Text(
            _t(context, 'Nothing on sale right now.',
                'لا توجد منتجات مخفّضة حالياً.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final p in sale)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SaleRow(product: p),
          ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.applied,
    this.missing,
  });

  final Coupon offer;

  /// The current cart gets this one.
  final bool applied;

  /// How much the cart still needs for it.
  final double? missing;

  @override
  Widget build(BuildContext context) {
    final c = offer;
    return SpPress(
        child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: spInkCard(radius: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 78,
              alignment: Alignment.center,
              color: applied ? SpPal.green : SpPal.red,
              child: Text(
                c.valueLabel,
                style: SpTypography.titleMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title.of(context),
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${offerCondition(context, c)} · ${_until(context, c.expires)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                    if (applied || missing != null) ...[
                      const SizedBox(height: 6),
                      SpInkChip(
                        icon: applied ? Icons.check_circle : Icons.add,
                        iconColor: applied ? SpPal.green : SpPal.amber,
                        label: applied
                            ? _t(context, 'Your cart gets it', 'مطبّق على سلتك')
                            : _t(context, '${formatPrice(missing!)} to go',
                                'متبقٍ ${formatPrice(missing!)}'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }
}

class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final off = ((p.oldPrice! - p.price) / p.oldPrice! * 100).round();
    return InkWell(
      key: Key('sale-${p.id}'),
      onTap: () => spLeavePanel(context).push(AppRoutes.product(p.id)),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(8),
        decoration: spInkCard(),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 52,
                height: 52,
                child: spImage(
                  p.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: SpPal.stone),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        p.priceLabel,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatPrice(p.oldPrice!),
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SpInkChip(
              label: ltr('-$off%'),
              color: SpPal.red,
              textColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
