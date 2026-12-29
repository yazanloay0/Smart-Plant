import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../experts/chat_extras.dart';
import '../store/application/reviews_controller.dart';
import '../../core/geo/places.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../store/application/store_controller.dart';
import 'application/orders_controller.dart';
import 'order_tracking.dart';
import 'application/order_errors.dart';
import 'cart_screen.dart';

String orderStatusLabel(AppLocalizations l10n, OrderStatus s) => switch (s) {
      OrderStatus.processing => l10n.statusProcessing,
      OrderStatus.shipped => l10n.statusShipped,
      OrderStatus.delivered => l10n.statusDelivered,
      OrderStatus.cancelled => l10n.statusCancelled,
    };

Color orderStatusColor(OrderStatus s) => switch (s) {
      OrderStatus.processing => SpPal.amber,
      OrderStatus.shipped => SpPal.green,
      OrderStatus.delivered => SpPal.green,
      OrderStatus.cancelled => SpPal.red,
    };

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final orders = ref.watch(myOrdersProvider);

    return SpSubPage(
      eyebrow: l10n.ordersEyebrow,
      title: l10n.ordersTitle,
      pattern: SpTatreezPattern.diamond,
      children: [
        if (orders.isEmpty)
          SpEmptyState(
            icon: Icons.receipt_long_outlined,
            title: l10n.ordersEmptyTitle,
            body: l10n.ordersEmptyBody,
          )
        else
          for (final (i, o) in orders.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _OrderCard(order: o, initiallyExpanded: i == 0),
            ),
      ],
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order, required this.initiallyExpanded});

  final Order order;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final date = MaterialLocalizations.of(context).formatMediumDate(
      order.createdAt,
    );
    final color = orderStatusColor(order.status);

    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      // Its own Material so the tile's tap ripple shows over the card colour.
      child: Material(
        type: MaterialType.transparency,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            iconColor: SpPal.ink,
            collapsedIconColor: SpPal.ink,
            leading: SpPhoto(asset: order.items.first.imageAsset, size: 48),
            title: Text(
              l10n.orderNumber(order.id),
              style: SpTypography.labelLg.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpInkChip(
                    label: orderStatusLabel(l10n, order.status),
                    icon: Icons.circle,
                    iconColor: color,
                  ),
                  Text(
                    '$date · ${formatPrice(order.total)}',
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
                ],
              ),
            ),
            children: [
              if (order.status != OrderStatus.cancelled) ...[
                OrderStatusTrack(status: order.status),
                const SizedBox(height: 14),
                OrderTrackingPanel(order: order),
                const SizedBox(height: 14),
              ],
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () =>
                        context.push(AppRoutes.product(item.productId)),
                    child: Row(
                      children: [
                        SpPhoto(asset: item.imageAsset, size: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.fullName}  ×${item.quantity}',
                                style: SpTypography.bodyMd.copyWith(
                                  color: item.unavailable
                                      ? SpPal.muted
                                      : SpPal.ink,
                                  decoration: item.unavailable
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              if (item.unavailable)
                                Text(
                                  (Localizations.localeOf(context)
                                                  .languageCode ==
                                              'ar'
                                          ? 'غير متوفر لدى الشركة، ولم يُحتسب عليك'
                                          : "The company didn't have it; not charged") +
                                      (item.unavailableNote == null
                                          ? ''
                                          : ' · ${item.unavailableNote}'),
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpPal.red,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              if (order.status == OrderStatus.delivered &&
                                  !item.unavailable)
                                _RateItem(item: item),
                            ],
                          ),
                        ),
                        Text(
                          formatPrice(item.total),
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Divider(color: SpPal.ink.withValues(alpha: 0.3)),
              if (order.discount > 0)
                SpSummaryRow(
                  label: order.offerTitle?.of(context) ??
                      l10n.couponDiscount(order.couponCode ?? ''),
                  value: '-${formatPrice(order.discount)}',
                  valueColor: SpPal.green,
                ),
              SpSummaryRow(
                label: l10n.cartDelivery,
                value: order.deliveryFee == 0
                    ? l10n.cartFree
                    : formatPrice(order.deliveryFee),
              ),
              SpSummaryRow(
                label: l10n.cartTotal,
                value: formatPrice(order.total),
                bold: true,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 16, color: SpPal.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${order.address.label} · ${order.address.street}, '
                      '${cityIn(context, order.address.city)}',
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.payments_outlined,
                      size: 16, color: SpPal.muted),
                  const SizedBox(width: 6),
                  Text(
                    order.payment == PaymentMethod.cashOnDelivery
                        ? l10n.payCash
                        : l10n.payCard,
                    style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (order.status == OrderStatus.processing) ...[
                    Expanded(
                      child: SpInkButton(
                        label: l10n.orderCancel,
                        color: SpPal.card,
                        textColor: SpPal.red,
                        expand: true,
                        onPressed: () async {
                          final error = await ref
                              .read(ordersProvider.notifier)
                              .cancel(order.id);
                          if (!context.mounted) return;
                          spSnack(
                            context,
                            error != null
                                ? orderErrorText(context, error)
                                : l10n.orderCancelled(order.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: SpInkButton(
                      label: l10n.orderReorder,
                      expand: true,
                      onPressed: () {
                        final store =
                            ref.read(storeControllerProvider.notifier);
                        for (final item in order.items) {
                          if (item.unavailable) continue;
                          store.addToCart(
                              item.productId, item.quantity, item.variantId);
                        }
                        spSnack(context, l10n.orderReordered);
                        showCartPopover(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Under a delivered product: rate it right here, once.
class _RateItem extends ConsumerWidget {
  const _RateItem({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final mine = ref.watch(myReviewProvider(item.productId));
    if (mine != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: SpPal.amber),
          const SizedBox(width: 4),
          Text(
            ar ? 'قيّمته ${mine.stars} من 5' : 'You rated it ${mine.stars}/5',
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
        ],
      );
    }
    if (!ref.watch(canReviewProvider(item.productId))) {
      return const SizedBox.shrink();
    }
    return TextButton.icon(
      key: Key('rate-${item.productId}'),
      style: TextButton.styleFrom(
        foregroundColor: SpPal.green,
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(0, 40),
      ),
      icon: const Icon(Icons.star_outline_rounded, size: 18),
      label: Text(
        ar ? 'قيّم المنتج' : 'Rate this product',
        style: SpTypography.labelMd.copyWith(
          color: SpPal.green,
          fontWeight: FontWeight.w800,
        ),
      ),
      onPressed: () => showReviewSheet(
        context,
        title: item.name,
        submitLabel: ar ? 'إرسال' : 'Send',
        onSubmit: (stars, text) async {
          final error = await ref
              .read(reviewsProvider.notifier)
              .add(productId: item.productId, stars: stars, text: text);
          if (!context.mounted) return;
          spSnack(
            context,
            error == null
                ? AppLocalizations.of(context)!.reviewThanks
                : orderErrorText(context, error),
          );
        },
      ),
    );
  }
}

/// Placed → Preparing → On the way → Delivered, as a line of steps.
class OrderStatusTrack extends StatelessWidget {
  const OrderStatusTrack({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      l10n.orderTrackPlaced,
      l10n.statusProcessing,
      l10n.statusShipped,
      l10n.statusDelivered,
    ];
    final reached = switch (status) {
      OrderStatus.processing => 1,
      OrderStatus.shipped => 2,
      OrderStatus.delivered => 3,
      OrderStatus.cancelled => 0,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= reached ? SpPal.green : SpPal.card,
                    border: Border.all(color: kSpLine),
                  ),
                  child: i <= reached
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  steps[i],
                  textAlign: TextAlign.center,
                  style: SpTypography.labelSm.copyWith(
                    color: i <= reached ? SpPal.ink : SpPal.muted,
                    fontWeight:
                        i == reached ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
