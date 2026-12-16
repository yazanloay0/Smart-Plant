import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';

import '../../my_garden/my_garden_controller.dart';
import '../../orders/application/coupons.dart';
import '../../orders/application/orders_controller.dart';
import '../../profile/application/account_controllers.dart';
import '../../../core/session/session_provider.dart';
import '../../../core/models/localized_text.dart';

enum NotificationKind { water, waterSoon, order, tip, offer, weather, server }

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
    this.weather,
    this.server,
  });

  /// Written by the server (a new order for a company, an item a company
  /// couldn't supply, a new review...).
  final ServerNotification? server;

  final String id;
  final NotificationKind kind;
  final DateTime date;
  final String? plantId;
  final String? plantName;
  final int? days;
  final String? orderId;
  final OrderStatus? orderStatus;
  final String? couponCode;

  /// Weather reminders arrive written in both languages from the server.
  final WeatherReminder? weather;
}

/// One row of GET /notifications.
class ServerNotification {
  const ServerNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.date,
    required this.read,
    this.link,
  });

  final String id;

  /// order, unavailable, question, review, offer...
  final String kind;
  final LocalizedText title;
  final String body;
  final DateTime date;
  final bool read;

  /// Where it leads: 'order:SP-1050', or a staff section ('offers', 'reviews'...).
  final String? link;

  static ServerNotification fromJson(Map<String, dynamic> j) {
    final t = j['title'] as Map<String, dynamic>;
    return ServerNotification(
      id: j['id'] as String,
      kind: j['kind'] as String,
      title: LocalizedText(en: t['en'] as String, ar: t['ar'] as String),
      body: j['body'] as String? ?? '',
      date: DateTime.parse(j['createdAt'] as String).toLocal(),
      read: j['read'] as bool? ?? false,
      link: j['link'] as String?,
    );
  }

  ServerNotification asRead() => ServerNotification(
        id: id,
        kind: kind,
        title: title,
        body: body,
        date: date,
        read: true,
        link: link,
      );
}

/// The signed-in user's notifications from the server, checked again every
/// minute while the app is open.
class ServerNotificationsController extends Notifier<List<ServerNotification>> {
  Timer? _timer;

  @override
  List<ServerNotification> build() {
    final token = ref.watch(sessionProvider).token;
    _timer?.cancel();
    ref.onDispose(() => _timer?.cancel());
    if (token == null) return const [];
    Future.microtask(load);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => load());
    return const [];
  }

  Future<void> load() async {
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    try {
      final rows = await apiSend('GET', '/notifications', token: token) as List;
      state = [
        for (final r in rows.cast<Map<String, dynamic>>())
          ServerNotification.fromJson(r),
      ];
    } on ApiException catch (e) {
      debugPrint('Notifications not loaded (${e.code}).');
    }
  }

  void markAllRead() {
    if (state.every((n) => n.read)) return;
    state = [for (final n in state) n.asRead()];
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    apiSend('POST', '/notifications/read', token: token, body: const {})
        .catchError((Object e) {
      debugPrint('Notifications: not marked read ($e).');
      return null;
    });
  }
}

final serverNotificationsProvider =
    NotifierProvider<ServerNotificationsController, List<ServerNotification>>(
        ServerNotificationsController.new);

/// A reminder from GET /reminders: the forecast for my address checked
/// against my garden ("hot tomorrow, water early", "frost tonight").
class WeatherReminder {
  const WeatherReminder({
    required this.key,
    required this.kind,
    required this.title,
    required this.body,
  });

  final String key;

  /// heat, frost, rain or wind.
  final String kind;
  final LocalizedText title;
  final LocalizedText body;
}

/// Weather reminders for the signed-in user's garden (empty when signed out
/// or when the server or the forecast is unreachable).
final weatherRemindersProvider =
    FutureProvider<List<WeatherReminder>>((ref) async {
  final token = ref.watch(sessionProvider).token;
  // Ask again when plants are added or removed.
  ref.watch(gardenProvider.select((g) => g.length));
  if (token == null) return const [];
  try {
    final r = await apiSend('GET', '/reminders', token: token)
        as Map<String, dynamic>;
    return [
      for (final x in (r['reminders'] as List).cast<Map<String, dynamic>>())
        WeatherReminder(
          key: x['key'] as String,
          kind: x['kind'] as String,
          title: LocalizedText(
            en: x['titleEn'] as String,
            ar: x['titleAr'] as String,
          ),
          body: LocalizedText(
            en: x['bodyEn'] as String,
            ar: x['bodyAr'] as String,
          ),
        ),
    ];
  } on ApiException catch (e) {
    debugPrint('Weather reminders not loaded (${e.code}).');
    return const [];
  }
});

/// Watering reminders from the garden, order updates and a seasonal tip,
/// newest and most urgent first. Respects the notification settings.
final notificationsProvider = Provider<List<AppNotification>>((ref) {
  final fromServer = [
    for (final n in ref.watch(serverNotificationsProvider))
      AppNotification(
        id: 'srv-${n.id}',
        kind: NotificationKind.server,
        date: n.date,
        server: n,
      ),
  ];
  // Staff accounts only get what the server writes for them.
  if (ref.watch(sessionProvider).role != SessionRole.customer) {
    return fromServer;
  }

  final settings = ref.watch(settingsProvider);
  final garden = ref.watch(gardenProvider);
  final orders = ref.watch(myOrdersProvider);
  final now = DateTime.now();
  final out = <AppNotification>[...fromServer];

  if (settings.wateringReminders) {
    // Weather first: it can change what to do today.
    for (final w in ref.watch(weatherRemindersProvider).valueOrNull ??
        const <WeatherReminder>[]) {
      out.add(
        AppNotification(
          id: 'weather-${w.key}',
          kind: NotificationKind.weather,
          date: now,
          weather: w,
        ),
      );
    }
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
    // Only offers this customer can get (a welcome offer before the first
    // order only).
    for (final c in ref.watch(myOffersProvider)) {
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
  Set<String> build() {
    final token = ref.watch(sessionProvider).token;
    if (token != null) Future.microtask(() => _load(token));
    return <String>{};
  }

  Future<void> _load(String token) async {
    try {
      final r = await apiSend('GET', '/me/prefs', token: token)
          as Map<String, dynamic>;
      state = {...(r['readNotifications'] as List).cast<String>()};
    } on ApiException catch (e) {
      debugPrint('Notifications: read list not loaded (${e.code}).');
    }
  }

  void markAllRead(Iterable<String> ids) {
    // Server notifications keep their own "read" on the server.
    if (ids.any((id) => id.startsWith('srv-'))) {
      ref.read(serverNotificationsProvider.notifier).markAllRead();
    }
    ids = ids.where((id) => !id.startsWith('srv-'));
    if (ids.every(state.contains)) return;
    state = {...state, ...ids};
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    apiSend('PUT', '/me/prefs',
        token: token,
        body: {'readNotifications': state.toList()}).catchError((Object e) {
      debugPrint('Notifications: read list not saved ($e).');
      return null;
    });
  }
}

final readNotificationsProvider =
    NotifierProvider<ReadNotificationsController, Set<String>>(
        ReadNotificationsController.new);

final unreadNotificationCountProvider = Provider<int>((ref) {
  final read = ref.watch(readNotificationsProvider);
  return ref
      .watch(notificationsProvider)
      .where((n) => n.server != null ? !n.server!.read : !read.contains(n.id))
      .length;
});
