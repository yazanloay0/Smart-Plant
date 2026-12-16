import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_popover.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/application/shell_tab_provider.dart';
import '../store/application/store_controller.dart';
import 'application/order_errors.dart';
import 'application/orders_controller.dart';
import 'order_tracking.dart';
import 'orders_screen.dart';

/// Orders still moving (preparing or on the way): the count on the
/// header's orders button.
final activeOrderCountProvider = Provider<int>((ref) => ref
    .watch(myOrdersProvider)
    .where((o) =>
        o.status == OrderStatus.processing || o.status == OrderStatus.shipped)
    .length);

/// "My orders" as a quick panel over the current screen: where each order
/// is, and cancel while it's still being prepared. The full page (items,
/// totals, reorder) is one tap away.
Future<void> showMyOrders(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  return showSpPopover<void>(
    context,
    title: l10n.ordersTitle,
    icon: Icons.receipt_long_outlined,
    builder: (_) => const _OrdersList(),
    footer: Consumer(
      builder: (ctx, ref, _) => ref.watch(myOrdersProvider).isEmpty
          ? const SizedBox.shrink()
          : TextButton.icon(
              key: const Key('orders-open-page'),
              onPressed: () {
                final host = Navigator.of(ctx).overlay!.context;
                Navigator.of(ctx).pop();
                host.push(AppRoutes.orders);
              },
              icon: const Icon(Icons.open_in_full, size: 18),
              label: Text(ar ? 'كل التفاصيل' : 'All details'),
              style: TextButton.styleFrom(foregroundColor: SpPal.green),
            ),
    ),
  );
}

class _OrdersList extends ConsumerWidget {
  const _OrdersList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final orders = ref.watch(myOrdersProvider);

    if (orders.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 8),
          const SpIconBadge(icon: Icons.shopping_bag_outlined, size: 64),
          const SizedBox(height: 14),
          Text(
            l10n.ordersEmptyTitle,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ar
                ? 'عند الطلب من المتجر، يمكنك متابعة طلبك من هنا خطوة بخطوة.'
                : 'Order from the store and follow it here step by step.',
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 16),
          SpInkButton(
            key: const Key('orders-go-store'),
            label: ar ? 'الانتقال إلى المتجر' : 'Go to the store',
            icon: Icons.storefront_outlined,
            onPressed: () {
              ref.read(shellTabProvider.notifier).go(ShellTab.store);
              final host = Navigator.of(context).overlay!.context;
              Navigator.of(context).pop();
              host.go(AppRoutes.home);
            },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _OrderTile(order: o),
          ),
      ],
    );
  }
}

class _OrderTile extends ConsumerWidget {
  const _OrderTile({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final o = order;
    final date =
        MaterialLocalizations.of(context).formatMediumDate(o.createdAt);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SpPhoto(asset: o.items.first.imageAsset, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderNumber(o.id),
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '$date · ${formatPrice(o.total)} · '
                      '${l10n.orderItemsCount(o.itemCount)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              SpInkChip(
                label: orderStatusLabel(l10n, o.status),
                icon: Icons.circle,
                iconColor: orderStatusColor(o.status),
              ),
            ],
          ),
          // Lines a company didn't have: off the bill, said plainly.
          for (final i in o.unavailableItems)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: SpPal.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.remove_shopping_cart_outlined,
                        size: 16, color: SpPal.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? '${i.fullName} ×${i.quantity} غير متوفر، ولم يُحتسب عليك'
                                '${i.unavailableNote == null ? '' : ' (${i.unavailableNote})'}'
                            : "${i.fullName} ×${i.quantity} wasn't available; not charged",
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (o.status != OrderStatus.cancelled &&
              o.status != OrderStatus.delivered) ...[
            const SizedBox(height: 12),
            OrderStatusTrack(status: o.status),
            const SizedBox(height: 10),
            OrderTrackingPanel(order: o),
          ],
          if (o.status == OrderStatus.processing) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: Key('orders-cancel-${o.id}'),
                onPressed: () async {
                  final error =
                      await ref.read(ordersProvider.notifier).cancel(o.id);
                  if (!context.mounted) return;
                  spSnack(
                    context,
                    error != null
                        ? orderErrorText(context, error)
                        : l10n.orderCancelled(o.id),
                  );
                },
                icon: const Icon(Icons.close, size: 16),
                label: Text(l10n.orderCancel),
                style: TextButton.styleFrom(foregroundColor: SpPal.red),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
