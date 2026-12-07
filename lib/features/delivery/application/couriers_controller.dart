import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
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

  /// A courier from GET /couriers. [id] stays the app's own id for the
  /// known team (so saved sessions and orders still match).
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

/// Demo password for both courier accounts.
const String kCourierDemoPassword = 'Delivery@123';

class CouriersController extends Notifier<List<Courier>> {
  /// The built-in team, shown until the server's list arrives.
  static const List<Courier> _team = [
    Courier(
      id: 'c1',
      name: LocalizedText(en: 'Baraa Abu Halimeh', ar: 'براء أبو حليمة'),
      email: 'baraa@smartplant.com',
      phone: '+970 59 555 1010',
      vehicle: LocalizedText(en: 'Motorbike', ar: 'دراجة نارية'),
      zoneName: LocalizedText(
        en: 'Nablus and the north',
        ar: 'نابلس والشمال',
      ),
      zoneCities: [
        'Nablus',
        'نابلس',
        'Asira ash-Shamaliya',
        'عصيرة الشمالية',
        'Tubas',
        'طوباس',
        'Jenin',
        'جنين',
        'Tulkarm',
        'طولكرم',
        'Qalqilya',
        'قلقيلية',
      ],
    ),
    Courier(
      id: 'c2',
      name: LocalizedText(en: 'Mohammad Dawabsheh', ar: 'محمد دوابشة'),
      email: 'mohammad@smartplant.com',
      phone: '+970 59 555 2020',
      vehicle: LocalizedText(en: 'Delivery van', ar: 'فان توصيل'),
      zoneName: LocalizedText(
        en: 'Ramallah and the south',
        ar: 'رام الله والجنوب',
      ),
      zoneCities: [
        'Ramallah',
        'رام الله',
        'Bethlehem',
        'بيت لحم',
        'Hebron',
        'الخليل',
      ],
    ),
  ];

  @override
  List<Courier> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return _team;
  }

  /// Loads the delivery team (any signed-in account may see it).
  Future<void> load() async {
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    try {
      final rows = await apiSend('GET', '/couriers', token: token);
      final list = (rows as List).cast<Map<String, dynamic>>();
      if (list.isEmpty) return;
      state = [
        for (final r in list)
          Courier.fromJson(r,
              id: _team
                      .where((c) => c.email == '${r['email']}'.toLowerCase())
                      .firstOrNull
                      ?.id ??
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

  /// Starts or ends a shift; the screen changes at once and goes back if
  /// the server says no.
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
