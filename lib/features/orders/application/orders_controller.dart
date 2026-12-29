import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';
import '../../delivery/application/couriers_controller.dart';
import '../../profile/application/account_controllers.dart';
import 'orders_api.dart';
import '../../store/application/store_controller.dart';
import '../../../core/models/localized_text.dart';

/// processing → (courier assigned) → shipped (picked up) → delivered.
enum OrderStatus { processing, shipped, delivered, cancelled }

enum PaymentMethod { cashOnDelivery, cardOnDelivery }

class OrderItem {
  const OrderItem({
    this.id,
    required this.productId,
    required String name,
    this.nameEn,
    this.nameAr,
    required this.imageAsset,
    required this.price,
    required this.quantity,
    this.variantId,
    this.variantLabel,
    this.companyId,
    this.unavailableAt,
    this.unavailableNote,
  }) : savedName = name;

  /// The line's id on the server (null in the offline demo).
  final String? id;
  final String productId;

  final String savedName;
  final String? nameEn;
  final String? nameAr;

  /// The name in the app's language.
  String get name {
    final n = StoreProduct.lang == 'ar' ? nameAr : nameEn;
    return n == null || n.isEmpty ? savedName : n;
  }
  final String imageAsset;
  final double price;
  final int quantity;

  /// The size chosen ("كبير", "1 كغم"), for products with sizes.
  final String? variantId;
  final String? variantLabel;

  /// The company that sells it.
  final String? companyId;

  /// The company couldn't supply it: it left the bill.
  final DateTime? unavailableAt;
  final String? unavailableNote;

  bool get unavailable => unavailableAt != null;

  /// "كفوف زراعة · كبير"
  String get fullName => variantLabel == null ? name : '$name · $variantLabel';

  /// Lines the company didn't have cost nothing.
  double get total => unavailable ? 0 : price * quantity;
}

class OrderCompany {
  const OrderCompany({required this.id, required this.name, this.readyAt});

  final String id;
  final String name;
  final DateTime? readyAt;

  bool get ready => readyAt != null;
}

class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.address,
    required this.payment,
    required this.status,
    required this.deliveryFee,
    this.customerName = 'Elena Haddad',
    this.courierId,
    this.pickedUpAt,
    this.deliveredAt,
    this.discount = 0,
    this.couponCode,
    this.offerTitle,
    this.companies = const [],
  });

  final String id;
  final String customerName;
  final DateTime createdAt;
  final List<OrderItem> items;
  final Address address;
  final PaymentMethod payment;
  final OrderStatus status;
  final double deliveryFee;

  /// Courier the admin assigned; null until then.
  final String? courierId;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;

  /// Taken off by the offer the order got.
  final double discount;
  final String? couponCode;

  /// Name of that offer ("15% off orders over ₪250").
  final LocalizedText? offerTitle;

  /// The companies whose products are in it, each with its "ready" mark.
  final List<OrderCompany> companies;

  /// Whether [companyId] said its part is ready.
  bool readyFor(String companyId) =>
      companies.any((c) => c.id == companyId && c.ready);

  /// Companies that still have something to pack for this order.
  List<OrderCompany> get notReady => [
        for (final c in companies)
          if (!c.ready &&
              items.any((i) => i.companyId == c.id && !i.unavailable))
            c,
      ];

  /// Every company packed its part (nothing to wait for at pick-up).
  bool get allReady => notReady.isEmpty;

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.total);

  /// Nothing left on the bill (every line unavailable): nothing to pay.
  double get total =>
      items.every((i) => i.unavailable) ? 0 : subtotal - discount + deliveryFee;
  int get itemCount =>
      items.fold(0, (sum, i) => sum + (i.unavailable ? 0 : i.quantity));

  /// Lines a company said it doesn't have.
  List<OrderItem> get unavailableItems => [
        for (final i in items)
          if (i.unavailable) i
      ];

  /// Preparing but already given to a courier.
  bool get isAssigned => status == OrderStatus.processing && courierId != null;

  /// Waiting for the admin to pick a courier.
  bool get needsCourier =>
      status == OrderStatus.processing && courierId == null;

  LatLng get destination => address.point;

  Order copyWith({
    OrderStatus? status,
    String? courierId,
    bool clearCourier = false,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
  }) =>
      Order(
        id: id,
        createdAt: createdAt,
        items: items,
        address: address,
        payment: payment,
        status: status ?? this.status,
        deliveryFee: deliveryFee,
        customerName: customerName,
        courierId: clearCourier ? null : (courierId ?? this.courierId),
        pickedUpAt: pickedUpAt ?? this.pickedUpAt,
        deliveredAt: deliveredAt ?? this.deliveredAt,
        discount: discount,
        couponCode: couponCode,
        offerTitle: offerTitle,
        companies: companies,
      );

  Order withStatus(OrderStatus next) => copyWith(status: next);
}

class OrdersController extends Notifier<List<Order>> {
  final Map<String, String> _courierOf = {};

  void _nameCouriers() {
    final couriers = ref.read(couriersProvider.notifier);
    state = [
      for (final o in state)
        o.courierId == null && _courierOf[o.id] != null
            ? o.copyWith(courierId: couriers.byEmail(_courierOf[o.id]!)?.id)
            : o,
    ];
  }

  String? get _token => ref.read(sessionProvider).token;

  Order _fromServer(ServerOrder s) {
    final email = s.courierEmail;
    if (email == null) {
      _courierOf.remove(s.order.id);
      return s.order;
    }
    _courierOf[s.order.id] = email;
    final id = ref.read(couriersProvider.notifier).byEmail(email)?.id;
    return s.order.copyWith(courierId: id);
  }

  /// Loads the orders this account may see (GET /orders).
  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      final rows = await OrdersApi.list(token);
      state = [for (final r in rows) _fromServer(r)];
    } on ApiException catch (e) {
      debugPrint('Orders: not loaded (${e.code}).');
    }
  }

  /// Puts the server's copy of one order into the list.
  void _put(ServerOrder s) {
    final o = _fromServer(s);
    final i = state.indexWhere((x) => x.id == o.id);
    state =
        i < 0 ? [o, ...state] : [for (final x in state) x.id == o.id ? o : x];
  }

  /// Runs a server action on one order; returns an error code or null.
  Future<String?> _remote(
      Future<ServerOrder> Function(String token) call) async {
    final token = _token;
    if (token == null) return 'no_token';
    try {
      _put(await call(token));
      return null;
    } on ApiException catch (e) {
      await load();
      return e.code;
    }
  }

  @override
  List<Order> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) {
        if (next.token == null) {
          state = const [];
          return;
        }
        load();
      }
    });
    ref.listen<List<Courier>>(couriersProvider, (_, __) => _nameCouriers());
    Future.microtask(load);
    // A visitor (not signed in) has nothing yet.
    return <Order>[];
  }

  Future<(Order?, String?)> placeOrder({
    required List<CartLine> lines,
    required Address address,
    required PaymentMethod payment,
  }) async {
    final token = _token;
    if (token == null) return (null, 'no_token');
    final store = ref.read(storeControllerProvider.notifier);
    try {
      final s = await OrdersApi.place(
        token,
        items: {for (final l in lines) l.key: l.quantity},
        address: address,
        payment: payment,
      );
      _put(s);
      await store.clearCart();
      await store.load(); // stock changed on the server
      return (_fromServer(s), null);
    } on ApiException catch (e) {
      if (e.code != 'network') return (null, e.code);
      load();
      return (null, 'order_unsure');
    }
  }

  /// Admin: move an order along (or cancel it).
  Future<String?> setStatus(String id, OrderStatus status) =>
      _remote((t) => OrdersApi.setStatus(t, id, status));

  /// Admin: give the order to a courier (or take it back with null).
  Future<String?> assignCourier(String id, String? courierId) {
    final email = courierId == null
        ? null
        : ref.read(couriersProvider.notifier).byId(courierId)?.email;
    return _remote((t) => OrdersApi.assign(t, id, email));
  }

  /// Company: its part of the order is packed and ready (or not after all).
  Future<String?> markReady(String id, bool ready) =>
      _remote((t) => OrdersApi.ready(t, id, ready));

  Future<String?> markUnavailable(
      String id, OrderItem item, String note) async {
    if (item.id == null) return 'not_found';
    final error = await _remote(
        (t) => OrdersApi.unavailable(t, id, item.id!, note.trim()));
    if (error == null) ref.read(storeControllerProvider.notifier).load();
    return error;
  }

  /// Courier: collected the parcel at the warehouse.
  Future<String?> pickUp(String id) => _remote((t) => OrdersApi.pickUp(t, id));

  /// Courier: handed the parcel to the customer.
  Future<String?> markDelivered(String id) =>
      _remote((t) => OrdersApi.deliver(t, id));

  Future<String?> cancel(String id) async {
    final error = await _remote((t) => OrdersApi.cancel(t, id));
    if (error == null) {
      await ref.read(storeControllerProvider.notifier).load();
    }
    return error;
  }
}

final ordersProvider =
    NotifierProvider<OrdersController, List<Order>>(OrdersController.new);

/// Orders of the signed-in customer (the admin sees [ordersProvider]).
final myOrdersProvider = Provider<List<Order>>((ref) {
  final name = ref.watch(sessionProvider).name;
  return [
    for (final o in ref.watch(ordersProvider))
      if (o.customerName == name) o,
  ];
});

/// Orders given to the signed-in courier, active ones first.
final myDeliveriesProvider = Provider<List<Order>>((ref) {
  final id = ref.watch(sessionProvider).courierId;
  final mine = [
    for (final o in ref.watch(ordersProvider))
      if (o.courierId != null && o.courierId == id) o,
  ];
  int rank(Order o) => switch (o.status) {
        OrderStatus.shipped => 0,
        OrderStatus.processing => 1,
        OrderStatus.delivered => 2,
        OrderStatus.cancelled => 3,
      };
  mine.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : b.createdAt.compareTo(a.createdAt);
  });
  return mine;
});
