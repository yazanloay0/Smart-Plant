import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/models/localized_text.dart';
import '../../store/application/store_controller.dart';
import 'orders_controller.dart';

/// An offer on the whole cart, set by the admin. Offers apply on their own
/// at checkout: the order gets the best one it qualifies for, nothing to
/// type. Either [percent] or [amount] is set. [code] is only an internal
/// name.
class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.starts,
    required this.expires,
    this.percent,
    this.amount,
    this.minSubtotal = 0,
    this.firstOrderOnly = false,
  });

  final String code;
  final LocalizedText title;
  final int? percent;
  final double? amount;
  final double minSubtotal;

  /// First and last day it runs (the whole last day counts).
  final DateTime starts;
  final DateTime expires;

  /// Only on a customer's first order (a welcome offer).
  final bool firstOrderOnly;

  bool get isActive {
    final now = DateTime.now();
    return !now.isBefore(starts) &&
        now.isBefore(expires.add(const Duration(days: 1)));
  }

  /// "10%" or "$5".
  String get valueLabel => percent != null
      ? '$percent%'
      : formatPrice(amount!).replaceAll('.00', '');

  double discountOn(double subtotal) {
    if (!isActive || subtotal < minSubtotal) return 0;
    final d = percent != null ? subtotal * percent! / 100 : (amount ?? 0);
    final capped = d > subtotal ? subtotal : d;
    return (capped * 100).roundToDouble() / 100;
  }
}

/// Built-in offers, shown until the server's list loads (GET /coupons).
final List<Coupon> kSampleCoupons = [
  Coupon(
    code: 'WELCOME5',
    title: const LocalizedText(
      en: '₪20 off your first order over ₪100',
      ar: 'خصم ₪20 على طلبك الأول إذا زاد على ₪100',
    ),
    amount: 20,
    minSubtotal: 100,
    firstOrderOnly: true,
    starts: DateTime(2026, 1, 1),
    expires: DateTime(2027, 3, 31),
  ),
  Coupon(
    code: 'BALCONY15',
    title: const LocalizedText(
      en: '15% off orders over ₪250',
      ar: 'خصم 15% على الطلبات التي تزيد على ₪250',
    ),
    percent: 15,
    minSubtotal: 250,
    starts: DateTime(2026, 11, 1),
    expires: DateTime(2027, 1, 15),
  ),
];

/// The offers running today, from the server; the built-in ones when the
/// server is down.
class CouponsController extends Notifier<List<Coupon>> {
  @override
  List<Coupon> build() {
    Future.microtask(load);
    return [
      for (final c in kSampleCoupons)
        if (c.isActive) c,
    ];
  }

  Future<void> load() async {
    try {
      final rows = await apiSend('GET', '/coupons') as List;
      state = [
        for (final r in rows.cast<Map<String, dynamic>>())
          Coupon(
            code: r['code'] as String,
            title: LocalizedText(
              en: r['titleEn'] as String,
              ar: r['titleAr'] as String,
            ),
            percent: (r['percent'] as num?)?.toInt(),
            amount: (r['amount'] as num?)?.toDouble(),
            minSubtotal: (r['minSubtotal'] as num?)?.toDouble() ?? 0,
            firstOrderOnly: r['firstOrderOnly'] == true,
            starts: DateTime.parse(
              (r['starts'] as String?) ?? '2000-01-01',
            ),
            expires: DateTime.parse(r['expires'] as String),
          ),
      ];
    } on ApiException catch (e) {
      debugPrint('Offers: using built-in offers (${e.code}).');
    }
  }
}

final couponsProvider =
    NotifierProvider<CouponsController, List<Coupon>>(CouponsController.new);

/// True until the customer has an order that wasn't cancelled.
final isFirstOrderProvider = Provider<bool>((ref) =>
    !ref.watch(myOrdersProvider).any((o) => o.status != OrderStatus.cancelled));

/// Offers this customer can get at all (a welcome offer only before the
/// first order).
final myOffersProvider = Provider<List<Coupon>>((ref) {
  final first = ref.watch(isFirstOrderProvider);
  return [
    for (final c in ref.watch(couponsProvider))
      if (c.isActive && (!c.firstOrderOnly || first)) c,
  ];
});

/// The best offer for a cart of [subtotal], as the server will pick it.
Coupon? bestOfferFor(double subtotal, List<Coupon> offers) {
  Coupon? best;
  var most = 0.0;
  for (final c in offers) {
    final d = c.discountOn(subtotal);
    if (d > most) {
      most = d;
      best = c;
    }
  }
  return best;
}

/// The offer the current cart gets right now.
final cartOfferProvider = Provider<Coupon?>((ref) {
  final subtotal = ref.watch(storeControllerProvider).cartTotal;
  return bestOfferFor(subtotal, ref.watch(myOffersProvider));
});

/// The next better offer within reach: "add $X more for ...".
final nextOfferProvider = Provider<({Coupon offer, double missing})?>((ref) {
  final subtotal = ref.watch(storeControllerProvider).cartTotal;
  if (subtotal <= 0) return null;
  final now = ref.watch(cartOfferProvider)?.discountOn(subtotal) ?? 0;
  ({Coupon offer, double missing})? next;
  for (final c in ref.watch(myOffersProvider)) {
    if (c.minSubtotal <= subtotal) continue;
    // Would it beat today's discount once the cart reaches its minimum?
    if (c.discountOn(c.minSubtotal) <= now) continue;
    final missing = c.minSubtotal - subtotal;
    if (next == null || missing < next.missing) {
      next = (offer: c, missing: missing);
    }
  }
  return next;
});
