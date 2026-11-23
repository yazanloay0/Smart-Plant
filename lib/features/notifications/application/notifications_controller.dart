import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../my_garden/my_garden_controller.dart';
import '../../orders/application/coupons.dart';
import '../../orders/application/orders_controller.dart';
import '../../profile/application/account_controllers.dart';

enum NotificationKind { water, waterSoon, order, tip, offer }

/// A notification built from the app's own state. The screen turns [kind] and
/// the fields below into translated text.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.date,
    this.plantId,
    this.plantName,
    this.days,
    this.orderId,
    this.orderStatus,
    this.couponCode,
  });

  final String id;
  final NotificationKind kind;
  final DateTime date;
  final String? plantId;
  final String? plantName;
  final int? days;
  final String? orderId;
  final OrderStatus? orderStatus;
  final String? couponCode;
}

/// Watering reminders from the garden, order updates and a seasonal tip,
/// newest and most urgent first. Respects the notification settings.
final notificationsProvider = Provider<List<AppNotification>>((ref) {
  final settings = ref.watch(settingsProvider);
  final garden = ref.watch(gardenProvider);
  final orders = ref.watch(myOrdersProvider);
  final now = DateTime.now();
  final out = <AppNotification>[];

  if (settings.wateringReminders) {
    for (final p in garden) {
      final days = p.waterInDays(now);
      if (days == null || days > 1) continue;
      out.add(
        AppNotification(
          id: 'water-${p.id}-${p.lastWatered?.millisecondsSinceEpoch}',
          kind: days <= 0 ? NotificationKind.water : NotificationKind.waterSoon,
          date: now,
          plantId: p.id,
          plantName: p.name,
          days: days,
        ),
      );
    }
  }

  if (settings.orderUpdates) {
    for (final o in orders) {
      if (o.status == OrderStatus.delivered &&
          now.difference(o.createdAt).inDays > 14) {
        continue;
      }
      out.add(
        AppNotification(
          id: 'order-${o.id}-${o.status.name}',
          kind: NotificationKind.order,
          date: o.createdAt,
          orderId: o.id,
          orderStatus: o.status,
        ),
      );
    }
  }

  // Offers only reach people who turned them on in Settings.
  if (settings.offers) {
    for (final c in kCoupons) {
      if (!c.isActive) continue;
      out.add(
        AppNotification(
          id: 'offer-${c.code}',
          kind: NotificationKind.offer,
          date: now,
          couponCode: c.code,
        ),
      );
    }
  }

  out.add(
    AppNotification(
      id: 'tip-${now.year}-${now.month}',
      kind: NotificationKind.tip,
      date: DateTime(now.year, now.month),
    ),
  );
  return out;
});

/// Ids the user has already opened.
class ReadNotificationsController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void markAllRead(Iterable<String> ids) => state = {...state, ...ids};
}

final readNotificationsProvider =
    NotifierProvider<ReadNotificationsController, Set<String>>(
        ReadNotificationsController.new);

final unreadNotificationCountProvider = Provider<int>((ref) {
  final read = ref.watch(readNotificationsProvider);
  return ref
      .watch(notificationsProvider)
      .where((n) => !read.contains(n.id))
      .length;
});
