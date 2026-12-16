import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';
import '../../delivery/application/couriers_controller.dart';
import '../../profile/application/account_controllers.dart';
import 'coupons.dart';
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

  /// The name saved with the order, and the product's names in both
  /// languages (null when the server didn't send them).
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

/// A company with products in an order, and when it said its part is
/// packed and ready for the courier (null: still preparing).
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

  /// Every company packed its part (nothing to wait for at pick-up).
  bool get allReady => companies.isNotEmpty && companies.every((c) => c.ready);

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
  int _nextNumber = 1043;

  /// True once the orders came from the server. Until then (or when the
  /// server is down or nobody is signed in) the sample orders below show.
  bool fromServer = false;

  String? get _token => ref.read(sessionProvider).token;

  /// Server orders name the courier by email; the app's delivery pages use
  /// their own courier ids ('c1', 'c2').
  Order _fromServer(ServerOrder s) {
    final email = s.courierEmail;
    if (email == null) return s.order;
    final id = ref.read(couriersProvider.notifier).byEmail(email)?.id;
    return s.order.copyWith(courierId: id);
  }

  /// Loads the orders this account may see (GET /orders).
  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      final rows = await OrdersApi.list(token);
      fromServer = true;
      state = [for (final r in rows) _fromServer(r)];
    } on ApiException catch (e) {
      debugPrint('Orders: using sample orders (${e.code}).');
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
    try {
      _put(await call(_token!));
      return null;
    } on ApiException catch (e) {
      await load();
      return e.code;
    }
  }

  bool get _online => fromServer && _token != null;

  @override
  List<Order> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) {
        if (next.token == null) {
          fromServer = false;
          state = const [];
          return;
        }
        load();
      }
    });
    Future.microtask(load);
    // A visitor (not signed in) has nothing yet.
    return <Order>[];
  }

  /// Turns the cart into an order and empties the cart. Online, the server
  /// prices it, applies the coupon and takes the stock; returns the order,
  /// or an error code ('out_of_stock', 'bad_coupon', 'network'...).
  Future<(Order?, String?)> placeOrder({
    String customerName = 'Elena Haddad',
    required List<CartLine> lines,
    required Address address,
    required PaymentMethod payment,
    Coupon? coupon,
  }) async {
    final store = ref.read(storeControllerProvider.notifier);
    if (_online) {
      try {
        final s = await OrdersApi.place(
          _token!,
          items: {for (final l in lines) l.key: l.quantity},
          address: address,
          payment: payment,
        );
        _put(s);
        store.clearCart();
        await store.load(); // stock changed on the server
        return (_fromServer(s), null);
      } on ApiException catch (e) {
        return (null, e.code);
      }
    }

    // Offline demo: the order lives on this device only.
    final subtotal = lines.fold(0.0, (double s, l) => s + l.total);
    final discount = coupon?.discountOn(subtotal) ?? 0;
    final order = Order(
      id: 'SP-${_nextNumber++}',
      createdAt: DateTime.now(),
      items: [
        for (final l in lines)
          OrderItem(
            productId: l.product.id,
            name: l.product.name,
            nameEn: l.product.nameEn,
            nameAr: l.product.nameAr,
            imageAsset: l.product.imageAsset,
            price: l.price,
            quantity: l.quantity,
            variantId: l.variant?.id,
            variantLabel: l.variant?.label,
          ),
      ],
      address: address,
      payment: payment,
      status: OrderStatus.processing,
      deliveryFee: deliveryFeeFor(subtotal),
      customerName: customerName,
      discount: discount,
      couponCode: discount > 0 ? coupon!.code : null,
      offerTitle: discount > 0 ? coupon!.title : null,
    );
    state = [order, ...state];
    for (final l in lines) {
      store.updateProduct(
        l.product.id,
        (p) => p.copyWith(stock: (p.stock - l.quantity).clamp(0, 1 << 30)),
        sync: false,
      );
    }
    store.clearCart();
    return (order, null);
  }

  void _update(String id, Order Function(Order) change) => state = [
        for (final o in state)
          if (o.id == id) change(o) else o,
      ];

  /// Admin: move an order along (or cancel it).
  Future<String?> setStatus(String id, OrderStatus status) async {
    if (_online) {
      return _remote((t) => OrdersApi.setStatus(t, id, status));
    }
    _update(id, (o) {
      final now = DateTime.now();
      return o.copyWith(
        status: status,
        pickedUpAt: status == OrderStatus.shipped ? now : null,
        deliveredAt: status == OrderStatus.delivered ? now : null,
      );
    });
    return null;
  }

  /// Admin: give the order to a courier (or take it back with null).
  Future<String?> assignCourier(String id, String? courierId) async {
    if (_online) {
      final email = courierId == null
          ? null
          : ref.read(couriersProvider.notifier).byId(courierId)?.email;
      return _remote((t) => OrdersApi.assign(t, id, email));
    }
    _update(
      id,
      (o) => courierId == null
          ? o.copyWith(clearCourier: true)
          : o.copyWith(courierId: courierId),
    );
    return null;
  }

  /// Company: its part of the order is packed and ready (or not after all).
  Future<String?> markReady(String id, bool ready) async {
    if (!_online) return 'offline';
    return _remote((t) => OrdersApi.ready(t, id, ready));
  }

  /// Company: it doesn't have this line; it leaves the bill and the
  /// customer and the admin are told.
  Future<String?> markUnavailable(
      String id, OrderItem item, String note) async {
    if (!_online || item.id == null) return 'offline';
    final error = await _remote(
        (t) => OrdersApi.unavailable(t, id, item.id!, note.trim()));
    if (error == null) ref.read(storeControllerProvider.notifier).load();
    return error;
  }

  /// Courier: collected the parcel at the warehouse.
  Future<String?> pickUp(String id) async {
    if (_online) return _remote((t) => OrdersApi.pickUp(t, id));
    _update(
      id,
      (o) => o.copyWith(
        status: OrderStatus.shipped,
        pickedUpAt: DateTime.now(),
      ),
    );
    return null;
  }

  /// Courier: handed the parcel to the customer.
  Future<String?> markDelivered(String id) async {
    if (_online) return _remote((t) => OrdersApi.deliver(t, id));
    _update(
      id,
      (o) => o.copyWith(
        status: OrderStatus.delivered,
        deliveredAt: DateTime.now(),
      ),
    );
    return null;
  }

  /// Customer (or admin): cancel while the order is still being prepared.
  /// Online, the server puts the stock back.
  Future<String?> cancel(String id) async {
    if (_online) {
      final error = await _remote((t) => OrdersApi.cancel(t, id));
      if (error == null) {
        await ref.read(storeControllerProvider.notifier).load();
      }
      return error;
    }
    _update(
      id,
      (o) => o.status == OrderStatus.processing
          ? o.copyWith(status: OrderStatus.cancelled, clearCourier: true)
          : o,
    );
    return null;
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
