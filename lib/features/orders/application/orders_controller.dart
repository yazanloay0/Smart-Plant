import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/geo/places.dart';
import '../../../core/session/session_provider.dart';
import '../../profile/application/account_controllers.dart';
import 'coupons.dart';
import '../../store/application/store_controller.dart';

/// processing → (courier assigned) → shipped (picked up) → delivered.
enum OrderStatus { processing, shipped, delivered, cancelled }

enum PaymentMethod { cashOnDelivery, cardOnDelivery }

/// Demo speed-up for live tracking: one real second = this many seconds on
/// the road, so a 15-minute trip takes ~90 s on screen.
const int kTrackingSpeedUp = 10;

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.imageAsset,
    required this.price,
    required this.quantity,
  });

  final String productId;
  final String name;
  final String imageAsset;
  final double price;
  final int quantity;

  double get total => price * quantity;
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

  /// Taken off by a coupon.
  final double discount;
  final String? couponCode;

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.total);
  double get total => subtotal - discount + deliveryFee;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  /// Preparing but already given to a courier.
  bool get isAssigned => status == OrderStatus.processing && courierId != null;

  /// Waiting for the admin to pick a courier.
  bool get needsCourier =>
      status == OrderStatus.processing && courierId == null;

  LatLng get destination => address.point;

  int get etaMinutesTotal => etaMinutes(kWarehouse, destination);

  /// 0..1 progress of the trip while shipped (demo speed-up applied).
  double tripProgress([DateTime? now]) {
    if (status == OrderStatus.delivered) return 1;
    if (status != OrderStatus.shipped || pickedUpAt == null) return 0;
    final elapsed = (now ?? DateTime.now()).difference(pickedUpAt!).inSeconds;
    final total = etaMinutesTotal * 60;
    return (elapsed * kTrackingSpeedUp / total).clamp(0.0, 1.0);
  }

  /// Minutes left on the road (0 when arrived).
  int minutesLeft([DateTime? now]) =>
      ((1 - tripProgress(now)) * etaMinutesTotal).ceil();

  /// Where the courier is: warehouse until pickup, then along the way.
  LatLng courierPosition([DateTime? now]) =>
      lerpLatLng(kWarehouse, destination, tripProgress(now));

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
      );

  Order withStatus(OrderStatus next) => copyWith(status: next);
}

class OrdersController extends Notifier<List<Order>> {
  int _nextNumber = 1043;

  // TODO(data layer): POST /orders and load the order history.
  @override
  List<Order> build() {
    final now = DateTime.now();
    return [
      // On the way to Elena right now: live tracking demo.
      Order(
        id: 'SP-1042',
        createdAt: now.subtract(const Duration(hours: 2)),
        items: const [
          OrderItem(
            productId: 'snake-plant',
            name: 'Snake Plant',
            imageAsset: 'assets/images/snake_plant_laurentii.jpg',
            price: 26,
            quantity: 1,
          ),
        ],
        address: const Address(
          id: 'a1',
          label: 'Home',
          city: 'Nablus',
          street: 'Rafidia St. 14',
          phone: '+970 59 123 4567',
          location: LatLng(32.2262, 35.2381),
        ),
        payment: PaymentMethod.cashOnDelivery,
        status: OrderStatus.shipped,
        deliveryFee: kDeliveryFee,
        courierId: 'c1',
        pickedUpAt: now.subtract(const Duration(seconds: 20)),
      ),
      Order(
        id: 'SP-1031',
        createdAt: now.subtract(const Duration(days: 24)),
        items: const [
          OrderItem(
            productId: 'peace-lily',
            name: 'Peace Lily',
            imageAsset: 'assets/images/store_peace_lily.jpg',
            price: 24,
            quantity: 1,
          ),
          OrderItem(
            productId: 'nordic-pot',
            name: 'Nordic Pot (8")',
            imageAsset: 'assets/images/store_nordic_pot.jpg',
            price: 22,
            quantity: 1,
          ),
        ],
        address: const Address(
          id: 'a1',
          label: 'Home',
          city: 'Nablus',
          street: 'Rafidia St. 14',
          phone: '+970 59 123 4567',
          location: LatLng(32.2262, 35.2381),
        ),
        payment: PaymentMethod.cardOnDelivery,
        status: OrderStatus.delivered,
        deliveryFee: kDeliveryFee,
        courierId: 'c1',
        pickedUpAt: now.subtract(const Duration(days: 23, hours: 2)),
        deliveredAt: now.subtract(const Duration(days: 23, hours: 1)),
      ),
      // Other customers' orders, seen by admins and couriers.
      Order(
        id: 'SP-1041',
        customerName: 'Omar Khaled',
        createdAt: now.subtract(const Duration(hours: 5)),
        items: const [
          OrderItem(
            productId: 'monstera',
            name: 'Monstera Deliciosa',
            imageAsset: 'assets/images/store_monstera.jpg',
            price: 34,
            quantity: 1,
          ),
        ],
        address: const Address(
          id: 'x1',
          label: 'Home',
          city: 'Jenin',
          street: 'Haifa St. 3',
          phone: '+970 56 222 1111',
          location: LatLng(32.4628, 35.2985),
        ),
        payment: PaymentMethod.cashOnDelivery,
        status: OrderStatus.processing,
        deliveryFee: kDeliveryFee,
      ),
      Order(
        id: 'SP-1039',
        customerName: 'Adam Nasser',
        createdAt: now.subtract(const Duration(hours: 3)),
        items: const [
          OrderItem(
            productId: 'bird-of-paradise',
            name: 'Bird of Paradise',
            imageAsset: 'assets/images/store_bird_of_paradise.jpg',
            price: 58,
            quantity: 1,
          ),
        ],
        address: const Address(
          id: 'x3',
          label: 'Home',
          city: 'Ramallah',
          street: 'Al-Masyoun, Building 7',
          phone: '+970 59 444 3333',
          location: LatLng(31.8945, 35.1934),
        ),
        payment: PaymentMethod.cardOnDelivery,
        status: OrderStatus.processing,
        deliveryFee: 0,
        courierId: 'c2',
      ),
      Order(
        id: 'SP-1040',
        customerName: 'Lina Saleh',
        createdAt: now.subtract(const Duration(days: 1)),
        items: const [
          OrderItem(
            productId: 'fiddle-leaf-fig',
            name: 'Fiddle Leaf Fig',
            imageAsset: 'assets/images/fiddle_leaf_fig.jpg',
            price: 45,
            quantity: 1,
          ),
          OrderItem(
            productId: 'neem-spray',
            name: 'Organic Neem Spray',
            imageAsset: 'assets/images/store_neem_spray.jpg',
            price: 14.5,
            quantity: 2,
          ),
        ],
        address: const Address(
          id: 'x2',
          label: 'Home',
          city: 'Bethlehem',
          street: 'Manger St. 21',
          phone: '+970 59 333 2222',
          location: LatLng(31.7043, 35.2071),
        ),
        payment: PaymentMethod.cardOnDelivery,
        status: OrderStatus.delivered,
        deliveryFee: 0,
        courierId: 'c2',
        pickedUpAt: now.subtract(const Duration(hours: 22)),
        deliveredAt: now.subtract(const Duration(hours: 21)),
      ),
    ];
  }

  /// Turns the cart into an order (newest first) and empties the cart.
  Order placeOrder({
    String customerName = 'Elena Haddad',
    required List<CartLine> lines,
    required Address address,
    required PaymentMethod payment,
    Coupon? coupon,
  }) {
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
            imageAsset: l.product.imageAsset,
            price: l.product.price,
            quantity: l.quantity,
          ),
      ],
      address: address,
      payment: payment,
      status: OrderStatus.processing,
      deliveryFee: deliveryFeeFor(subtotal),
      customerName: customerName,
      discount: discount,
      couponCode: discount > 0 ? coupon!.code : null,
    );
    state = [order, ...state];
    // Sold items leave the warehouse stock.
    final store = ref.read(storeControllerProvider.notifier);
    for (final l in lines) {
      store.updateProduct(
        l.product.id,
        (p) => p.copyWith(stock: (p.stock - l.quantity).clamp(0, 1 << 30)),
      );
    }
    store.clearCart();
    return order;
  }

  void _update(String id, Order Function(Order) change) => state = [
        for (final o in state)
          if (o.id == id) change(o) else o,
      ];

  /// Admin: move an order along (or cancel it).
  void setStatus(String id, OrderStatus status) => _update(id, (o) {
        final now = DateTime.now();
        return o.copyWith(
          status: status,
          pickedUpAt: status == OrderStatus.shipped ? now : null,
          deliveredAt: status == OrderStatus.delivered ? now : null,
        );
      });

  /// Admin: give the order to a courier (or take it back with null).
  void assignCourier(String id, String? courierId) => _update(
        id,
        (o) => courierId == null
            ? o.copyWith(clearCourier: true)
            : o.copyWith(courierId: courierId),
      );

  /// Courier: collected the parcel at the warehouse.
  void pickUp(String id) => _update(
        id,
        (o) => o.copyWith(
          status: OrderStatus.shipped,
          pickedUpAt: DateTime.now(),
        ),
      );

  /// Courier: handed the parcel to the customer.
  void markDelivered(String id) => _update(
        id,
        (o) => o.copyWith(
          status: OrderStatus.delivered,
          deliveredAt: DateTime.now(),
        ),
      );

  void cancel(String id) => _update(
        id,
        (o) => o.status == OrderStatus.processing
            ? o.copyWith(status: OrderStatus.cancelled, clearCourier: true)
            : o,
      );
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

/// Ticks every second while something is on the road, so maps and ETAs move.
final trackingClockProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});
