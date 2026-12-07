import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../seasonal/seasonal_data.dart';
import '../orders/application/coupons.dart';
import '../my_garden/my_garden_controller.dart';
import '../orders/orders_screen.dart';
import '../orders/orders_sheet.dart';
import '../../core/widgets/sp_popover.dart';
import 'application/notifications_controller.dart';
import '../shell/quick_panels.dart';
import '../orders/coupon_box.dart';
import '../../core/session/session_provider.dart';
import '../../core/widgets/staff_shell.dart';
import '../../core/widgets/sp_motion.dart';

/// The bell's quick panel over the current screen (same list as the page).
Future<void> showNotifications(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showSpPopover<void>(
    context,
    title: l10n.notificationsTitle,
    icon: Icons.notifications_outlined,
    builder: (_) => const NotificationsList(inPanel: true),
  );
}

/// The bell in a staff top bar, with the unread count.
StaffTopAction notificationsTopAction(BuildContext context, WidgetRef ref) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  return StaffTopAction(
    keyName: 'notifications',
    icon: Icons.notifications_outlined,
    label: ar ? 'الإشعارات' : 'Notifications',
    badge: ref.watch(unreadNotificationCountProvider),
    onTap: () => showNotifications(context),
  );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SpSubPage(
      eyebrow: l10n.notificationsEyebrow,
      title: l10n.notificationsTitle,
      pattern: SpTatreezPattern.flower,
      children: const [NotificationsList()],
    );
  }
}

/// The notifications, newest first. Showing them counts as reading them;
/// the ones that were new stay highlighted while they're on screen.
class NotificationsList extends ConsumerStatefulWidget {
  const NotificationsList({super.key, this.inPanel = false});

  /// In the bell's panel: opening one closes the panel first.
  final bool inPanel;

  @override
  ConsumerState<NotificationsList> createState() => _NotificationsListState();
}

class _NotificationsListState extends ConsumerState<NotificationsList> {
  /// Ids that were unread when the list opened.
  late final Set<String> _unreadOnOpen;

  @override
  void initState() {
    super.initState();
    final read = ref.read(readNotificationsProvider);
    final all = ref.read(notificationsProvider);
    _unreadOnOpen = {
      for (final n in all)
        if (n.server != null ? !n.server!.read : !read.contains(n.id)) n.id,
    };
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
    if (items.isEmpty) {
      return SpEmptyState(
        icon: Icons.notifications_none,
        title: l10n.notificationsEmptyTitle,
        body: l10n.notificationsEmptyBody,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final n in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _NotificationCard(
              n: n,
              unread: _unreadOnOpen.contains(n.id),
              inPanel: widget.inPanel,
            ),
          ),
      ],
    );
  }
}

Coupon? _offerOf(WidgetRef ref, String code) {
  for (final c in ref.watch(couponsProvider)) {
    if (c.code == code) return c;
  }
  return null;
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({
    required this.n,
    required this.unread,
    required this.inPanel,
  });

  final AppNotification n;
  final bool unread;
  final bool inPanel;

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
      NotificationKind.weather => (
          switch (n.weather!.kind) {
            'frost' => Icons.ac_unit,
            'heat' => Icons.local_fire_department_outlined,
            'rain' => Icons.umbrella_outlined,
            'wind' => Icons.air,
            _ => Icons.cloud_outlined,
          },
          switch (n.weather!.kind) {
            'frost' => SpPal.indigo,
            'heat' => SpPal.red,
            _ => SpPal.amber,
          },
          n.weather!.title.of(context),
          n.weather!.body.of(context),
        ),
      NotificationKind.server => (
          switch (n.server!.kind) {
            'order' => Icons.shopping_bag_outlined,
            'delivery' => Icons.two_wheeler,
            'unavailable' => Icons.remove_shopping_cart_outlined,
            'question' => Icons.help_outline,
            'review' => Icons.star_outline_rounded,
            'offer' => Icons.local_offer_outlined,
            _ => Icons.notifications_outlined,
          },
          switch (n.server!.kind) {
            'unavailable' => SpPal.red,
            'review' || 'offer' => SpPal.amber,
            'question' => SpPal.indigo,
            _ => SpPal.green,
          },
          n.server!.title.of(context),
          n.server!.body,
        ),
      NotificationKind.offer => (
          Icons.local_offer_outlined,
          SpPal.red,
          _offerOf(ref, n.couponCode!)?.title.of(context) ?? l10n.offersTitle,
          _offerOf(ref, n.couponCode!) == null
              ? ''
              : '${offerCondition(context, _offerOf(ref, n.couponCode!)!)} · '
                  '${Localizations.localeOf(context).languageCode == 'ar' ? 'بينطبق لحاله بالسلة' : 'applies on its own in the cart'}',
        ),
    };

    void open() {
      // In the bell's panel: close it first; the page underneath opens it.
      final host = inPanel ? Navigator.of(context).overlay!.context : context;
      if (inPanel) Navigator.of(context).pop();
      switch (n.kind) {
        case NotificationKind.water:
        case NotificationKind.waterSoon:
          host.push(AppRoutes.gardenPlant(n.plantId!));
        case NotificationKind.order:
          showMyOrders(host);
        case NotificationKind.tip:
          showSeasonal(host);
        case NotificationKind.offer:
          showOffers(host);
        case NotificationKind.weather:
          host.go(AppRoutes.home);
        case NotificationKind.server:
          final link = n.server!.link ?? '';
          final customer =
              ref.read(sessionProvider).role == SessionRole.customer;
          if (link.startsWith('order:')) {
            customer ? showMyOrders(host) : StaffShell.goTo(host, 'orders');
          } else if (link.isNotEmpty) {
            StaffShell.goTo(host, link);
          }
      }
    }

    return SpPress(
        child: InkWell(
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
    ));
  }
}
