import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/application/couriers_controller.dart';
import 'application/orders_controller.dart';

/// Customer view of where an order is. The status only moves when someone
/// does something: the admin gives it to a courier, the courier loads it at
/// the warehouse ("on the way"), then hands it over ("delivered"). Nothing
/// is guessed or animated.
class OrderTrackingPanel extends ConsumerWidget {
  const OrderTrackingPanel({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(couriersProvider);
    final courier = ref.read(couriersProvider.notifier).byId(order.courierId);
    final name = courier?.name.of(context) ?? '';
    final onRoad = order.status == OrderStatus.shipped;

    final message = switch (order.status) {
      OrderStatus.processing when courier == null => l10n.trackWaiting,
      OrderStatus.processing => l10n.trackAssigned(name),
      OrderStatus.shipped => l10n.trackOnTheWay(name),
      OrderStatus.delivered => l10n.trackDelivered(
          order.deliveredAt == null
              ? ''
              : MaterialLocalizations.of(context)
                  .formatMediumDate(order.deliveredAt!),
        ),
      OrderStatus.cancelled => '',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: spInkCard(color: SpPal.stone, radius: 10),
          child: Row(
            children: [
              Icon(
                switch (order.status) {
                  OrderStatus.delivered => Icons.check_circle_outline,
                  OrderStatus.shipped => Icons.local_shipping_outlined,
                  _ => Icons.inventory_2_outlined,
                },
                color: SpPal.green,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (courier != null && order.status != OrderStatus.delivered) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              SpIconBadge(
                icon: Icons.two_wheeler,
                color: Colors.white,
                background: onRoad ? SpPal.green : SpPal.amber,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.trackCourier,
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                    Text(
                      '$name · ${courier.vehicle.of(context)}',
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              SpInkChip(
                icon: Icons.phone,
                label: ltr(courier.phone),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
