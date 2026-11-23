import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../store/application/store_controller.dart';
import 'application/coupons.dart';
import 'coupon_box.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final store = ref.watch(storeControllerProvider);
    final controller = ref.read(storeControllerProvider.notifier);
    final lines = store.cartLines;
    final subtotal = store.cartTotal;
    final delivery = deliveryFeeFor(subtotal);
    final coupon = ref.watch(appliedCouponProvider);
    final discount = coupon?.discountOn(subtotal) ?? 0;

    return SpSubPage(
      eyebrow: l10n.cartEyebrow,
      title: l10n.cartTitle,
      pattern: SpTatreezPattern.diamond,
      bottomBar: lines.isEmpty
          ? null
          : Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cartTotal,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.muted,
                        ),
                      ),
                      Text(
                        formatPrice(subtotal - discount + delivery),
                        style: SpTypography.headlineMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                SpInkButton(
                  key: const Key('cart-checkout'),
                  label: l10n.cartCheckout,
                  icon: Icons.lock_outline,
                  onPressed: () => context.push(AppRoutes.checkout),
                ),
              ],
            ),
      children: [
        if (lines.isEmpty)
          SpEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: l10n.cartEmptyTitle,
            body: l10n.cartEmptyBody,
            action: SpInkButton(
              label: l10n.cartBrowse,
              icon: Icons.storefront_outlined,
              onPressed: () => spPopOrHome(context),
            ),
          )
        else ...[
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CartLineCard(
                line: line,
                onQuantity: (q) => controller.setQuantity(line.product.id, q),
                onRemove: () {
                  controller.removeFromCart(line.product.id);
                  spSnack(context, l10n.cartRemoved(line.product.name));
                },
              ),
            ),
          const SizedBox(height: 8),
          _FreeDeliveryHint(subtotal: subtotal),
          const SizedBox(height: 12),
          CouponBox(subtotal: subtotal),
          const SizedBox(height: 16),
          SpEmbroideredPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpSectionTitle(
                  title: l10n.cartSummary,
                  icon: Icons.receipt_long_outlined,
                ),
                const SizedBox(height: 10),
                SpSummaryRow(
                  label: l10n.cartSubtotal,
                  value: formatPrice(subtotal),
                ),
                if (discount > 0)
                  SpSummaryRow(
                    label: l10n.couponDiscount(coupon!.code),
                    value: '-${formatPrice(discount)}',
                    valueColor: SpPal.green,
                  ),
                SpSummaryRow(
                  label: l10n.cartDelivery,
                  value: delivery == 0 ? l10n.cartFree : formatPrice(delivery),
                  valueColor: delivery == 0 ? SpPal.green : SpPal.ink,
                ),
                Divider(color: SpPal.ink.withValues(alpha: 0.3)),
                SpSummaryRow(
                  label: l10n.cartTotal,
                  value: formatPrice(subtotal - discount + delivery),
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({
    required this.line,
    required this.onQuantity,
    required this.onRemove,
  });

  final CartLine line;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = line.product;

    return InkWell(
      onTap: () => context.push(AppRoutes.product(p.id)),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: spInkCard(shadow: spHardShadow(context, 3)),
        child: Row(
          children: [
            SpPhoto(asset: p.imageAsset, size: 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    p.nursery,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SpQuantityStepper(
                        value: line.quantity,
                        min: 1,
                        onChanged: onQuantity,
                      ),
                      const Spacer(),
                      Text(
                        formatPrice(line.total),
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.cartRemove,
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, color: SpPal.red),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreeDeliveryHint extends StatelessWidget {
  const _FreeDeliveryHint({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reached = subtotal >= kFreeDeliveryFrom;
    final progress = (subtotal / kFreeDeliveryFrom).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reached ? Icons.local_shipping : Icons.local_shipping_outlined,
                size: 18,
                color: SpPal.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reached
                      ? l10n.cartFreeDeliveryReached
                      : l10n.cartFreeDeliveryHint(
                          formatPrice(kFreeDeliveryFrom - subtotal),
                        ),
                  style: SpTypography.labelMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: SpPal.green,
              backgroundColor: SpPal.card,
            ),
          ),
        ],
      ),
    );
  }
}
