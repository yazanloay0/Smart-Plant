import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';

/// A discount code. Either [percent] or [amount] is set.
class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.expires,
    this.percent,
    this.amount,
    this.minSubtotal = 0,
  });

  final String code;
  final LocalizedText title;
  final int? percent;
  final double? amount;
  final double minSubtotal;
  final DateTime expires;

  bool get isActive => DateTime.now().isBefore(expires);

  double discountOn(double subtotal) {
    if (!isActive || subtotal < minSubtotal) return 0;
    final d = percent != null ? subtotal * percent! / 100 : (amount ?? 0);
    return d > subtotal ? subtotal : d;
  }
}

// TODO(data layer): GET /coupons.
final List<Coupon> kCoupons = [
  Coupon(
    code: 'OLIVE10',
    title: const LocalizedText(
      en: '10% off for the olive harvest season',
      ar: 'خصم 10% بموسم قطف الزيتون',
    ),
    percent: 10,
    expires: DateTime(2026, 12, 31),
  ),
  Coupon(
    code: 'WELCOME5',
    title: const LocalizedText(
      en: '\$5 off your order over \$30',
      ar: '5\$ خصم على الطلب فوق 30\$',
    ),
    amount: 5,
    minSubtotal: 30,
    expires: DateTime(2027, 3, 31),
  ),
  Coupon(
    code: 'BALCONY15',
    title: const LocalizedText(
      en: '15% off orders over \$60',
      ar: 'خصم 15% على الطلب فوق 60\$',
    ),
    percent: 15,
    minSubtotal: 60,
    expires: DateTime(2027, 1, 15),
  ),
];

Coupon? couponByCode(String code) {
  final c = code.trim().toUpperCase();
  for (final x in kCoupons) {
    if (x.code == c) return x;
  }
  return null;
}

/// Code typed in the cart; carried to checkout.
class AppliedCouponController extends Notifier<Coupon?> {
  @override
  Coupon? build() => null;

  void apply(Coupon? coupon) => state = coupon;
}

final appliedCouponProvider =
    NotifierProvider<AppliedCouponController, Coupon?>(
        AppliedCouponController.new);
