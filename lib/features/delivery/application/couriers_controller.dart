import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/server_status.dart';
import '../../../core/geo/places.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/session/session_provider.dart';

/// A member of the delivery team.
class Courier {
  const Courier({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.vehicle,
    required this.zoneName,
    required this.zoneCities,
    this.onShift = true,
    this.serverId,
  });

  /// The courier's account id on the server (null before the list loads).
  final String? serverId;

  final String id;
  final LocalizedText name;
  final String email;
  final String phone;
  final LocalizedText vehicle;
  final LocalizedText zoneName;

  /// Cities this courier normally covers (English and Arabic spellings).
  final List<String> zoneCities;

  /// Off-shift couriers can't receive new deliveries.
  final bool onShift;

  bool covers(String city) => zoneCities.contains(city.trim());

  Courier copyWith({bool? onShift}) => Courier(
        id: id,
        name: name,
        email: email,
        phone: phone,
        vehicle: vehicle,
        zoneName: zoneName,
        zoneCities: zoneCities,
        onShift: onShift ?? this.onShift,
        serverId: serverId,
      );

  factory Courier.fromJson(Map<String, dynamic> j, {required String id}) {
    final cities = <String>{};
    for (final c in (j['cities'] as List? ?? const []).cast<String>()) {
      cities.add(c);
      for (final (en, ar) in kCities) {
        if (c == en || c == ar) cities.addAll([en, ar]);
      }
    }
    String str(String k) => (j[k] as String?) ?? '';
    return Courier(
      id: id,
      serverId: j['id'] as String,
      name: LocalizedText(en: str('nameEn'), ar: str('nameAr')),
      email: str('email').toLowerCase(),
      phone: str('phone'),
      vehicle: LocalizedText(en: str('vehicleEn'), ar: str('vehicleAr')),
      zoneName: LocalizedText(en: str('zoneEn'), ar: str('zoneAr')),
      zoneCities: cities.toList(),
      onShift: j['onShift'] != false,
    );
  }
}

/// App ids fixed by email; every other courier is 'c-<server id>'.
const Map<String, String> kCourierAppIds = {
  'baraa@smartplant.com': 'c1',
  'mohammad@smartplant.com': 'c2',
};

class CouriersController extends Notifier<List<Courier>> {
  /// True once the team came from the server (/couriers).
  bool fromServer = false;

  @override
  List<Courier> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return const [];
  }

  /// Loads the delivery team (any signed-in account may see it).
  Future<void> load() async {
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    try {
      final rows = await apiSend('GET', '/couriers', token: token);
      final list = (rows as List).cast<Map<String, dynamic>>();
      fromServer = true;
      state = [
        for (final r in list)
          Courier.fromJson(r,
              id: kCourierAppIds['${r['email']}'.toLowerCase()] ??
                  'c-${r['id']}'),
      ];
    } on ApiException catch (e) {
      debugPrint('Couriers: not loaded (${e.code}).');
    }
  }

  Courier? byId(String? id) {
    for (final c in state) {
      if (c.id == id) return c;
    }
    return null;
  }

  Courier? byEmail(String email) {
    final e = email.trim().toLowerCase();
    for (final c in state) {
      if (c.email == e) return c;
    }
    return null;
  }

  Future<void> setOnShift(String id, bool value) async {
    final before = state;
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(onShift: value) else c,
    ];
    final serverId = byId(id)?.serverId;
    if (serverId == null) return;
    try {
      await apiSend('PATCH', '/couriers/$serverId/shift',
          token: ref.read(sessionProvider).token, body: {'onShift': value});
    } on ApiException catch (e) {
      debugPrint('Couriers: shift not saved (${e.code}).');
      noteUnsaved();
      state = before;
    }
  }

  /// The on-shift courier whose zone covers [city], else any on-shift one.
  Courier? suggestFor(String city) {
    final onShift = [
      for (final c in state)
        if (c.onShift) c,
    ];
    for (final c in onShift) {
      if (c.covers(city)) return c;
    }
    return onShift.isEmpty ? null : onShift.first;
  }
}

final couriersProvider =
    NotifierProvider<CouriersController, List<Courier>>(CouriersController.new);
