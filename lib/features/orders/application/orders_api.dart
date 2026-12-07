import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../core/api/api_client.dart';
import '../../profile/application/account_controllers.dart';
import 'orders_controller.dart';
import '../../../core/models/localized_text.dart';

/// An order from the server, plus the courier's email (the app maps it to
/// its own courier id).
typedef ServerOrder = ({Order order, String? courierEmail});

/// Calls to /orders on the backend. All of them throw [ApiException].
abstract final class OrdersApi {
  static Future<List<ServerOrder>> list(String token) async {
    final rows = await _send('GET', '/orders', token) as List;
    return [for (final r in rows) fromJson(r as Map<String, dynamic>)];
  }

  static Future<ServerOrder> place(
    String token, {
    required Map<String, int> items,
    required Address address,
    required PaymentMethod payment,
    String? couponCode,
  }) async =>
      fromJson(await _send('POST', '/orders', token, {
        'items': [
          // Cart keys: the product id, or "id::variantId" for a size.
          for (final e in items.entries)
            {
              'productId': e.key.split('::').first,
              if (e.key.contains('::')) 'variantId': e.key.split('::').last,
              'quantity': e.value,
            },
        ],
        'address': {
          'label': address.label,
          'city': address.city,
          'street': address.street,
          'phone': address.phone,
          'lat': address.point.latitude,
          'lng': address.point.longitude,
        },
        'payment': _paymentName(payment),
        if (couponCode != null) 'couponCode': couponCode,
      }) as Map<String, dynamic>);

  static Future<ServerOrder> cancel(String token, String code) async =>
      fromJson(await _send('POST', '/orders/$code/cancel', token)
          as Map<String, dynamic>);

  static Future<ServerOrder> assign(
    String token,
    String code,
    String? courierEmail,
  ) async =>
      fromJson(await _send('PATCH', '/orders/$code/assign', token,
          {'courierEmail': courierEmail}) as Map<String, dynamic>);

  static Future<ServerOrder> setStatus(
    String token,
    String code,
    OrderStatus status,
  ) async =>
      fromJson(await _send(
              'PATCH', '/orders/$code/status', token, {'status': status.name})
          as Map<String, dynamic>);

  static Future<ServerOrder> pickUp(String token, String code) async =>
      fromJson(await _send('POST', '/orders/$code/pickup', token)
          as Map<String, dynamic>);

  static Future<ServerOrder> deliver(String token, String code) async =>
      fromJson(await _send('POST', '/orders/$code/deliver', token)
          as Map<String, dynamic>);

  static Future<ServerOrder> unavailable(
    String token,
    String code,
    String itemId,
    String note,
  ) async =>
      fromJson(await _send('POST', '/orders/$code/items/$itemId/unavailable',
          token, {'note': note}) as Map<String, dynamic>);

  static Future<ServerOrder> ready(
          String token, String code, bool ready) async =>
      fromJson(
          await _send('POST', '/orders/$code/ready', token, {'ready': ready})
              as Map<String, dynamic>);

  static String _paymentName(PaymentMethod p) => switch (p) {
        PaymentMethod.cashOnDelivery => 'cash_on_delivery',
        PaymentMethod.cardOnDelivery => 'card_on_delivery',
      };

  static ServerOrder fromJson(Map<String, dynamic> j) {
    DateTime? time(Object? v) =>
        v == null ? null : DateTime.parse(v as String).toLocal();
    final a = j['address'] as Map<String, dynamic>;
    final lat = (a['lat'] as num?)?.toDouble();
    final lng = (a['lng'] as num?)?.toDouble();
    final order = Order(
      id: j['id'] as String,
      customerName: j['customerName'] as String,
      createdAt: time(j['createdAt'])!,
      pickedUpAt: time(j['pickedUpAt']),
      deliveredAt: time(j['deliveredAt']),
      status: OrderStatus.values.byName(j['status'] as String),
      payment: j['payment'] == 'card_on_delivery'
          ? PaymentMethod.cardOnDelivery
          : PaymentMethod.cashOnDelivery,
      deliveryFee: (j['deliveryFee'] as num).toDouble(),
      discount: (j['discount'] as num?)?.toDouble() ?? 0,
      couponCode: j['couponCode'] as String?,
      offerTitle: j['offer'] == null
          ? null
          : LocalizedText(
              en: (j['offer'] as Map)['en'] as String,
              ar: (j['offer'] as Map)['ar'] as String,
            ),
      address: Address(
        id: '',
        label: a['label'] as String,
        city: a['city'] as String,
        street: a['street'] as String,
        phone: a['phone'] as String,
        location: lat == null || lng == null ? null : LatLng(lat, lng),
      ),
      companies: [
        for (final c in (j['companies'] as List? ?? const [])
            .cast<Map<String, dynamic>>())
          OrderCompany(
            id: c['id'].toString(),
            name: c['name'] as String,
            readyAt: time(c['readyAt']),
          ),
      ],
      items: [
        for (final i in (j['items'] as List).cast<Map<String, dynamic>>())
          OrderItem(
            id: i['id']?.toString(),
            productId: i['productId'] as String,
            name: i['name'] as String,
            nameEn: i['nameEn'] as String?,
            nameAr: i['nameAr'] as String?,
            imageAsset: i['imageAsset'] as String,
            price: (i['price'] as num).toDouble(),
            quantity: (i['quantity'] as num).toInt(),
            variantId: i['variantId']?.toString(),
            variantLabel: i['variantLabel'] as String?,
            companyId: i['companyId']?.toString(),
            unavailableAt: time(i['unavailableAt']),
            unavailableNote: i['unavailableNote'] as String?,
          ),
      ],
    );
    return (order: order, courierEmail: j['courierEmail'] as String?);
  }

  static Future<Object?> _send(
    String method,
    String path,
    String token, [
    Map<String, dynamic>? body,
  ]) async {
    final http.Response res;
    try {
      final req = http.Request(method, Uri.parse('$kApiBase$path'))
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        });
      if (body != null) req.body = jsonEncode(body);
      res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 20)),
      );
    } catch (_) {
      throw const ApiException('network', 'Could not reach the server.');
    }
    final Object? decoded =
        res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    final m = decoded is Map ? decoded : const {};
    throw ApiException(
      m['code']?.toString() ?? 'http_${res.statusCode}',
      m['detail']?.toString(),
      res.statusCode,
    );
  }
}
