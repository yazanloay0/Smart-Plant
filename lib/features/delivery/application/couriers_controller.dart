import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';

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
  });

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
      );
}

/// Demo password for both courier accounts.
const String kCourierDemoPassword = 'Delivery@123';

class CouriersController extends Notifier<List<Courier>> {
  // TODO(data layer): GET /couriers.
  @override
  List<Courier> build() => const [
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

  void setOnShift(String id, bool value) => state = [
        for (final c in state)
          if (c.id == id) c.copyWith(onShift: value) else c,
      ];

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
