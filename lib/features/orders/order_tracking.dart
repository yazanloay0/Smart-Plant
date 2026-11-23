import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/application/couriers_controller.dart';
import '../delivery/delivery_map.dart';
import 'application/orders_controller.dart';

/// Customer view of where an order is: status line, courier card and a
/// live map once the courier has picked it up.
class OrderTrackingPanel extends ConsumerWidget {
  const OrderTrackingPanel({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final now = ref.watch(trackingClockProvider).value ?? DateTime.now();
    ref.watch(couriersProvider);
    final courier = ref.read(couriersProvider.notifier).byId(order.courierId);
    final name = courier?.name.of(context) ?? '';
    final onRoad = order.status == OrderStatus.shipped;
    final arrived = onRoad && order.tripProgress(now) >= 1;

    final message = switch (order.status) {
      OrderStatus.processing when courier == null => l10n.trackWaiting,
      OrderStatus.processing => l10n.trackAssigned(name),
      OrderStatus.shipped when arrived => l10n.trackArrived(name),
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
          decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
          child: Row(
            children: [
              Icon(
                onRoad ? Icons.two_wheeler : Icons.local_shipping_outlined,
                color: onRoad ? SpPal.red : SpPal.green,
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
              if (onRoad && !arrived)
                Text(
                  l10n.etaMinutes(order.minutesLeft(now)),
                  style: SpTypography.labelMd.copyWith(
                    color: SpPal.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
        if (courier != null && order.status != OrderStatus.delivered) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const SpIconBadge(
                icon: Icons.two_wheeler,
                color: Colors.white,
                background: SpPal.red,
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
        if (onRoad) ...[
          const SizedBox(height: 10),
          DeliveryMap(
            height: 220,
            pins: [
              MapPin(
                point: order.destination,
                kind: MapPinKind.customer,
                label: l10n.mapCustomer,
              ),
              MapPin(
                point: order.courierPosition(now),
                kind: MapPinKind.courier,
                label: name,
              ),
            ],
            routes: [order.destination],
          ),
        ],
      ],
    );
  }
}
