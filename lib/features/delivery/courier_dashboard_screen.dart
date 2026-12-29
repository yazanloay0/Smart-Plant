import '../feedback/feedback.dart';
import 'package:flutter/material.dart';
import '../notifications/notifications_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/geo/places.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../shell/presentation/server_notice.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/staff_shell.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/orders_controller.dart';
import '../orders/orders_screen.dart';
import '../store/application/store_controller.dart';
import 'application/couriers_controller.dart';
import 'delivery_map.dart';
import '../vendors/vendor_orders.dart';
import '../orders/application/order_errors.dart';
import '../../core/widgets/sp_motion.dart';

String deliveryStageLabel(AppLocalizations l10n, Order o) =>
    o.isAssigned && o.allReady ? l10n.statusAssigned : orderStatusLabel(l10n, o.status);

class CourierDashboardScreen extends ConsumerWidget {
  const CourierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String arText) => ar ? arText : en;
    final session = ref.watch(sessionProvider);
    final courier =
        ref.watch(couriersProvider.notifier).byId(session.courierId);
    ref.watch(couriersProvider);

    if (courier == null) {
      // Their page needs the list from the server first.
      if (session.role == SessionRole.courier &&
          !ref.read(couriersProvider.notifier).fromServer) {
        return const Scaffold(
          backgroundColor: SpPal.paper,
          body: Center(child: LoadingOrRetry()),
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }

    final deliveries = ref.watch(myDeliveriesProvider);
    final toLoad = [
      for (final o in deliveries)
        if (o.isAssigned) o,
    ];
    final onRoad = [
      for (final o in deliveries)
        if (o.status == OrderStatus.shipped) o,
    ];
    final done = [
      for (final o in deliveries)
        if (o.status == OrderStatus.delivered) o,
    ];
    final cash = done
        .where((o) => o.payment == PaymentMethod.cashOnDelivery)
        .fold(0.0, (s, o) => s + o.total);
    final cashToCollect = onRoad
        .where((o) => o.payment == PaymentMethod.cashOnDelivery)
        .fold(0.0, (s, o) => s + o.total);

    Widget muted(String text) => Text(
          text,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        );

    Widget step(String n, String title, String hint, List<Order> orders) =>
        StaffPanel(
          title: '$n. $title',
          trailing: SpInkChip(label: '${orders.length}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              muted(hint),
              const SizedBox(height: 12),
              for (final o in orders)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DeliveryCard(order: o),
                ),
            ],
          ),
        );

    return StaffShell(
      roleLabel: t('Delivery', 'توصيل'),
      userName: courier.name.of(context),
      subtitle: courier.zoneName.of(context),
      topActions: [notificationsTopAction(context, ref)],
      onLogout: () {
        ref.read(sessionProvider.notifier).signOut();
        context.go(AppRoutes.welcome);
      },
      sections: [
        StaffSection(
          icon: Icons.local_shipping_outlined,
          label: t('Today', 'مهامي اليوم'),
          keyName: 'today',
          badge: toLoad.length,
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaffToggle(
                key: const Key('courier-shift'),
                value: courier.onShift,
                onLabel: t('On shift', 'على الدوام'),
                offLabel: t('Off shift', 'خارج الدوام'),
                onChanged: (v) => ref
                    .read(couriersProvider.notifier)
                    .setOnShift(courier.id, v),
              ),
              const SizedBox(height: 6),
              muted(
                '${courier.vehicle.of(context)} · '
                '${l10n.courierZone(courier.zoneName.of(context))}',
              ),
              const SizedBox(height: 16),
              StaffStatGrid(
                children: [
                  StaffStat(
                    icon: Icons.warehouse_outlined,
                    color: SpPal.amber,
                    value: '${toLoad.length}',
                    label:
                        t('To load at the warehouse', 'للاستلام من المستودع'),
                  ),
                  StaffStat(
                    icon: Icons.two_wheeler,
                    color: SpPal.green,
                    value: '${onRoad.length}',
                    label: t('On the way', 'قيد التوصيل'),
                  ),
                  StaffStat(
                    icon: Icons.payments_outlined,
                    color: SpPal.indigo,
                    value: formatPrice(cashToCollect),
                    label: t('Cash to collect', 'مبالغ نقدية للتحصيل'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (toLoad.isEmpty && onRoad.isEmpty)
                StaffPanel(
                  title: l10n.courierMyDeliveries,
                  icon: Icons.local_shipping_outlined,
                  child: muted(l10n.courierNoDeliveries),
                )
              else ...[
                if (toLoad.isNotEmpty)
                  step(
                    '1',
                    t('Load at the warehouse', 'الاستلام من المستودع'),
                    t(
                      'Go to the warehouse, load these orders, then tap '
                          '"Loaded, on my way" on each one.',
                      'توجّه إلى المستودع واستلم هذه الطلبات، ثم اضغط '
                          '«تم الاستلام» على كل طلب.',
                    ),
                    toLoad,
                  ),
                if (onRoad.isNotEmpty)
                  step(
                    toLoad.isEmpty ? '1' : '2',
                    t('Deliver to the customer', 'التوصيل إلى العميل'),
                    t(
                      'Hand each order over, collect the cash if it is cash '
                          'on delivery, then tap "Delivered".',
                      'سلّم كل طلب لصاحبه، وحصّل المبلغ نقداً إذا كان الدفع عند '
                          'الاستلام، ثم اضغط «تم التسليم».',
                    ),
                    onRoad,
                  ),
                StaffPanel(
                  title: t('Where to', 'وجهة التوصيل'),
                  icon: Icons.map_outlined,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: DeliveryMap(
                      height: 240,
                      pins: [
                        for (final o in [...toLoad, ...onRoad])
                          MapPin(
                            point: o.destination,
                            kind: MapPinKind.customer,
                            label: o.customerName,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        StaffSection(
          icon: Icons.history,
          label: t('History', 'السجل'),
          keyName: 'history',
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaffStatGrid(
                children: [
                  StaffStat(
                    icon: Icons.check_circle_outline,
                    color: SpPal.green,
                    value: '${done.length}',
                    label: t('Delivered', 'الطلبات المسلّمة'),
                  ),
                  StaffStat(
                    icon: Icons.payments_outlined,
                    color: SpPal.amber,
                    value: formatPrice(cash),
                    label: t('Cash collected', 'المبالغ المحصّلة'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (done.isEmpty)
                muted(t('No deliveries yet.', 'لم تُسلّم أي طلب بعد.'))
              else
                for (final o in done)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _DoneRow(order: o),
                  ),
            ],
          ),
        ),
        StaffSection(
          icon: Icons.support_agent_outlined,
          label: t('Complaints & feedback', 'الشكاوى والملاحظات'),
          keyName: 'feedback',
          builder: (context) => const FeedbackPanel(),
        ),
      ],
    );
  }
}

class _DeliveryCard extends ConsumerWidget {
  const _DeliveryCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String arText) => ar ? arText : en;
    final o = order;
    final km = roadKm(kWarehouse, o.destination).toStringAsFixed(1);
    final onRoad = o.status == OrderStatus.shipped;
    final orders = ref.read(ordersProvider.notifier);

    Widget line(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  text,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
        );

    return SpPress(
        child: Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(color: SpPal.paper),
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
                iconColor: onRoad ? SpPal.green : SpPal.amber,
                label: deliveryStageLabel(l10n, o),
              ),
            ],
          ),
          OrderReadyLine(order: o),
          const SizedBox(height: 8),
          line(
            Icons.location_on_outlined,
            SpPal.red,
            '${o.address.street}, ${cityName(o.address.city, arabic: ar)} · '
            '${l10n.distanceKm(km)}',
          ),
          line(Icons.phone_outlined, SpPal.green, ltr(o.address.phone)),
          line(
            Icons.inventory_2_outlined,
            SpPal.muted,
            [
              for (final i in o.items)
                if (!i.unavailable) '${i.fullName} ×${i.quantity}',
            ].join('، '),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: spInkCard(color: SpPal.stone, radius: 8),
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (o.isAssigned && !o.allReady)
            SpInkButton(
              key: Key('pickup-wait-${o.id}'),
              label: t('Not packed yet · check again',
                  'لم يُجهَّز بعد · تحقق مجدداً'),
              icon: Icons.refresh_rounded,
              color: SpPal.card,
              textColor: SpPal.ink,
              expand: true,
              onPressed: () async {
                await orders.load();
                if (!context.mounted) return;
                final now = ref
                    .read(ordersProvider)
                    .where((x) => x.id == o.id)
                    .firstOrNull;
                if (now == null || now.allReady) return;
                spSnack(context, orderErrorText(context, 'not_ready'));
              },
            )
          else if (o.isAssigned)
            SpInkButton(
              key: Key('pickup-${o.id}'),
              label: t('Loaded, on my way', 'تم الاستلام'),
              icon: Icons.inventory_2_outlined,
              color: SpPal.amber,
              expand: true,
              onPressed: () async {
                final error = await orders.pickUp(o.id);
                if (!context.mounted) return;
                spSnack(
                  context,
                  error != null
                      ? orderErrorText(context, error)
                      : l10n.courierPickedUp(o.id),
                );
              },
            )
          else if (onRoad)
            SpInkButton(
              key: Key('deliver-${o.id}'),
              label: t('Delivered', 'تم التسليم'),
              icon: Icons.check_circle_outline,
              expand: true,
              onPressed: () async {
                final error = await orders.markDelivered(o.id);
                if (!context.mounted) return;
                spSnack(
                  context,
                  error != null
                      ? orderErrorText(context, error)
                      : l10n.courierDone(o.id),
                );
              },
            ),
        ],
      ),
    ));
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
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: SpPal.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ltr(order.id)} · ${order.customerName}',
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  l10n.trackDelivered(date),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          Text(
            formatPrice(order.total),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
