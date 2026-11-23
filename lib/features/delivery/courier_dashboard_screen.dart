import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/geo/places.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/orders_controller.dart';
import '../orders/orders_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../store/application/store_controller.dart';
import 'application/couriers_controller.dart';
import 'delivery_map.dart';

/// Label for an order's delivery stage, including "ready for pickup".
String deliveryStageLabel(AppLocalizations l10n, Order o) =>
    o.isAssigned ? l10n.statusAssigned : orderStatusLabel(l10n, o.status);

/// The courier's app: shift switch, today's numbers, a map of the active
/// trip and the list of deliveries with pick-up / delivered buttons.
class CourierDashboardScreen extends ConsumerWidget {
  const CourierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final courier =
        ref.watch(couriersProvider.notifier).byId(session.courierId);
    ref.watch(couriersProvider);

    if (courier == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }

    // Rebuild every second so the courier marker and ETA move.
    final now = ref.watch(trackingClockProvider).value ?? DateTime.now();
    final deliveries = ref.watch(myDeliveriesProvider);
    final active = [
      for (final o in deliveries)
        if (o.status == OrderStatus.processing ||
            o.status == OrderStatus.shipped)
          o,
    ];
    final done = [
      for (final o in deliveries)
        if (o.status == OrderStatus.delivered) o,
    ];
    final onRoad = active.where((o) => o.status == OrderStatus.shipped);

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SpTatreezBand.subtle(cell: 2.5),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          const SpBrandMark(height: 34),
                          const Spacer(),
                          const SpLanguageButton(),
                          IconButton(
                            key: const Key('courier-logout'),
                            tooltip: l10n.logout,
                            onPressed: () {
                              ref.read(sessionProvider.notifier).signOut();
                              context.go(AppRoutes.welcome);
                            },
                            icon: const Icon(Icons.logout, color: SpPal.red),
                          ),
                        ],
                      ),
                    ),
                    SpPageHeading(
                      eyebrow: l10n.courierTitle.toUpperCase(),
                      title: l10n.courierHello(courier.name.of(context)),
                      subtitle:
                          '${courier.vehicle.of(context)} · ${l10n.courierZone(courier.zoneName.of(context))}',
                    ),
                    const SizedBox(height: 18),
                    SpEmbroideredPanel(
                      child: Row(
                        children: [
                          SpAvatarArch(
                            initials: courier.name
                                .of(context)
                                .split(' ')
                                .take(2)
                                .map((p) => p.substring(0, 1))
                                .join(),
                            size: 60,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.courierOnShift,
                                  style: SpTypography.labelLg.copyWith(
                                    color: SpPal.ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  l10n.courierOnShiftSub,
                                  style: SpTypography.labelMd.copyWith(
                                    color: SpPal.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            key: const Key('courier-shift'),
                            value: courier.onShift,
                            onChanged: (v) => ref
                                .read(couriersProvider.notifier)
                                .setOnShift(courier.id, v),
                            activeThumbColor: Colors.white,
                            activeTrackColor: SpPal.green,
                            inactiveThumbColor: SpPal.ink,
                            inactiveTrackColor: SpPal.stone,
                            trackOutlineColor:
                                const WidgetStatePropertyAll(SpPal.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            icon: Icons.inventory_2_outlined,
                            color: SpPal.amber,
                            value:
                                '${active.where((o) => o.isAssigned).length}',
                            label: l10n.courierToPickUp,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Stat(
                            icon: Icons.two_wheeler,
                            color: SpPal.red,
                            value: '${onRoad.length}',
                            label: l10n.courierOnRoad,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Stat(
                            icon: Icons.check_circle_outline,
                            color: SpPal.green,
                            value: '${done.length}',
                            label: l10n.courierDeliveredToday,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DeliveryMap(
                      height: 280,
                      pins: [
                        for (final o in active)
                          MapPin(
                            point: o.destination,
                            kind: MapPinKind.customer,
                            label: o.customerName,
                          ),
                        for (final o in onRoad)
                          MapPin(
                            point: o.courierPosition(now),
                            kind: MapPinKind.courier,
                          ),
                      ],
                      routes: [for (final o in active) o.destination],
                    ),
                    const SizedBox(height: 22),
                    SpSectionTitle(
                      title: l10n.courierMyDeliveries,
                      icon: Icons.local_shipping_outlined,
                    ),
                    const SizedBox(height: 10),
                    if (active.isEmpty)
                      Text(
                        l10n.courierNoDeliveries,
                        style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                      )
                    else
                      for (final o in active)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _DeliveryCard(order: o, now: now),
                        ),
                    if (done.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      SpSectionTitle(
                        title: l10n.courierHistory,
                        icon: Icons.history,
                      ),
                      const SizedBox(height: 10),
                      for (final o in done)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _DoneRow(order: o),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryCard extends ConsumerWidget {
  const _DeliveryCard({required this.order, required this.now});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final o = order;
    final km = roadKm(kWarehouse, o.destination).toStringAsFixed(1);
    final onRoad = o.status == OrderStatus.shipped;
    final arrived = onRoad && o.tripProgress(now) >= 1;
    final orders = ref.read(ordersProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(
        color: onRoad ? SpPal.card : SpPal.paper,
        shadow: spHardShadow(context, 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${ltr(o.id)} · ${o.customerName}',
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SpInkChip(
                icon: Icons.circle,
                iconColor: onRoad ? SpPal.red : SpPal.amber,
                label: deliveryStageLabel(l10n, o),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: SpPal.red),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${o.address.street}, ${o.address.city}',
                  style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 16, color: SpPal.green),
              const SizedBox(width: 6),
              Text(
                ltr(o.address.phone),
                style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
              ),
              const Spacer(),
              Text(
                '${l10n.distanceKm(km)} · '
                '${l10n.etaMinutes(onRoad ? o.minutesLeft(now) : o.etaMinutesTotal)}',
                style: SpTypography.labelMd.copyWith(
                  color: SpPal.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: spInkCard(color: SpPal.stone, radius: 8, width: 1.1),
            child: Row(
              children: [
                Icon(
                  o.payment == PaymentMethod.cashOnDelivery
                      ? Icons.payments_outlined
                      : Icons.credit_card,
                  size: 18,
                  color: SpPal.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    o.payment == PaymentMethod.cashOnDelivery
                        ? l10n.courierCollect(formatPrice(o.total))
                        : l10n.courierCardPaid(formatPrice(o.total)),
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  l10n.orderItemsCount(o.itemCount),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          if (onRoad) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: o.tripProgress(now),
                minHeight: 6,
                color: SpPal.red,
                backgroundColor: SpPal.stone,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (o.isAssigned)
            SpInkButton(
              key: Key('pickup-${o.id}'),
              label: l10n.courierPickUp,
              icon: Icons.inventory_2_outlined,
              color: SpPal.amber,
              expand: true,
              onPressed: () {
                orders.pickUp(o.id);
                spSnack(context, l10n.courierPickedUp(o.id));
              },
            )
          else if (onRoad)
            SpInkButton(
              key: Key('deliver-${o.id}'),
              label: l10n.courierDeliver,
              icon: Icons.check_circle_outline,
              color:
                  arrived ? SpPal.green : SpPal.green.withValues(alpha: 0.85),
              expand: true,
              onPressed: () {
                orders.markDelivered(o.id);
                spSnack(context, l10n.courierDone(o.id));
              },
            ),
        ],
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = order.deliveredAt == null
        ? ''
        : MaterialLocalizations.of(context)
            .formatMediumDate(order.deliveredAt!);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: spInkCard(radius: 10, width: 1.1),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: SpPal.green, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${ltr(order.id)} · ${order.customerName} · ${order.address.city}',
              style: SpTypography.labelMd.copyWith(color: SpPal.ink),
            ),
          ),
          Text(
            l10n.trackDelivered(date),
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      child: Column(
        children: [
          SpIconBadge(icon: icon, color: color, size: 34),
          const SizedBox(height: 8),
          Text(
            value,
            style: SpTypography.headlineMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
        ],
      ),
    );
  }
}
