import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../local_plants/local_plants_data.dart';
import '../orders/application/coupons.dart';
import '../my_garden/my_garden_controller.dart';
import '../orders/orders_screen.dart';
import 'application/notifications_controller.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// Ids that were unread when the page opened, so they stay highlighted
  /// while the user looks at them.
  late final Set<String> _unreadOnOpen;

  @override
  void initState() {
    super.initState();
    final read = ref.read(readNotificationsProvider);
    final all = ref.read(notificationsProvider);
    _unreadOnOpen = {
      for (final n in all)
        if (!read.contains(n.id)) n.id,
    };
    // Opening the page counts as reading everything.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(readNotificationsProvider.notifier)
          .markAllRead(all.map((n) => n.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = ref.watch(notificationsProvider);

    return SpSubPage(
      eyebrow: l10n.notificationsEyebrow,
      title: l10n.notificationsTitle,
      pattern: SpTatreezPattern.flower,
      children: [
        if (items.isEmpty)
          SpEmptyState(
            icon: Icons.notifications_none,
            title: l10n.notificationsEmptyTitle,
            body: l10n.notificationsEmptyBody,
          )
        else
          for (final n in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NotificationCard(
                n: n,
                unread: _unreadOnOpen.contains(n.id),
              ),
            ),
      ],
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({required this.n, required this.unread});

  final AppNotification n;
  final bool unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final month = DateTime.now().month;

    final (IconData icon, Color color, String title, String body) =
        switch (n.kind) {
      NotificationKind.water => (
          Icons.water_drop,
          SpPal.red,
          l10n.notifWaterTitle(n.plantName!),
          l10n.notifWaterBody(-(n.days ?? 0)),
        ),
      NotificationKind.waterSoon => (
          Icons.water_drop_outlined,
          SpPal.green,
          l10n.notifWaterSoonTitle(n.plantName!),
          l10n.notifWaterSoonBody,
        ),
      NotificationKind.order => (
          Icons.local_shipping_outlined,
          orderStatusColor(n.orderStatus!),
          l10n.notifOrderTitle(n.orderId!),
          orderStatusLabel(l10n, n.orderStatus!),
        ),
      NotificationKind.tip => (
          Icons.calendar_month,
          SpPal.amber,
          l10n.notifTipTitle,
          kSeasonalCalendar[month - 1].care.of(context),
        ),
      NotificationKind.offer => (
          Icons.local_offer_outlined,
          SpPal.red,
          l10n.notifOfferTitle(n.couponCode!),
          couponByCode(n.couponCode!)?.title.of(context) ?? '',
        ),
    };

    void open() {
      switch (n.kind) {
        case NotificationKind.water:
        case NotificationKind.waterSoon:
          context.push(AppRoutes.gardenPlant(n.plantId!));
        case NotificationKind.order:
          context.push(AppRoutes.orders);
        case NotificationKind.tip:
          context.push(AppRoutes.seasonal);
        case NotificationKind.offer:
          context.push(AppRoutes.offers);
      }
    }

    return InkWell(
      onTap: open,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: spInkCard(
          color: unread ? SpPal.card : SpPal.paper,
          shadow: unread ? spHardShadow(context, 3) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpIconBadge(icon: icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: SpPal.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: SpTypography.bodyMd.copyWith(
                      color: SpPal.muted,
                      height: 1.45,
                    ),
                  ),
                  if (n.kind == NotificationKind.water ||
                      n.kind == NotificationKind.waterSoon) ...[
                    const SizedBox(height: 10),
                    SpInkButton(
                      label: l10n.notifWaterNow,
                      icon: Icons.water_drop,
                      onPressed: () {
                        ref.read(gardenProvider.notifier).water(n.plantId!);
                        final p = ref.read(gardenProvider.notifier).byId(
                              n.plantId!,
                            );
                        spSnack(
                          context,
                          l10n.plantWatered(
                            n.plantName!,
                            p?.waterEveryDays ?? 7,
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
