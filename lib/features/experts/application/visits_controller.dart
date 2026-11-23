import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/session/session_provider.dart';
import '../../profile/application/account_controllers.dart';

enum VisitStatus { pending, accepted, declined, done }

/// Two-hour windows the engineer works in.
const List<String> kVisitSlots = [
  '09:00 – 11:00',
  '11:00 – 13:00',
  '13:00 – 15:00',
  '15:00 – 17:00',
];

/// A customer asking the engineer to come and look at their plants.
class Visit {
  const Visit({
    required this.id,
    required this.expertId,
    required this.customerName,
    required this.day,
    required this.slot,
    required this.address,
    required this.note,
    required this.status,
  });

  final String id;
  final String expertId;
  final String customerName;

  /// Date only (time is in [slot]).
  final DateTime day;
  final String slot;
  final Address address;
  final String note;
  final VisitStatus status;

  Visit withStatus(VisitStatus s) => Visit(
        id: id,
        expertId: expertId,
        customerName: customerName,
        day: day,
        slot: slot,
        address: address,
        note: note,
        status: s,
      );
}

class VisitsController extends Notifier<List<Visit>> {
  int _next = 3;

  // TODO(data layer): GET/POST /visits.
  @override
  List<Visit> build() {
    final today = DateTime.now();
    DateTime day(int plus) =>
        DateTime(today.year, today.month, today.day + plus);
    return [
      Visit(
        id: 'vs1',
        expertId: 'e1',
        customerName: 'Omar Khaled',
        day: day(2),
        slot: kVisitSlots[0],
        address: const Address(
          id: 'x1',
          label: 'Home',
          city: 'Jenin',
          street: 'Haifa St. 3',
          phone: '+970 56 222 1111',
          location: LatLng(32.4628, 35.2985),
        ),
        note: 'الحاكورة فيها بندورة وخيار، الأوراق صفرا من تحت.',
        status: VisitStatus.pending,
      ),
      Visit(
        id: 'vs2',
        expertId: 'e1',
        customerName: 'Elena Haddad',
        day: day(4),
        slot: kVisitSlots[2],
        address: const Address(
          id: 'a1',
          label: 'Home',
          city: 'Nablus',
          street: 'Rafidia St. 14',
          phone: '+970 59 123 4567',
          location: LatLng(32.2262, 35.2381),
        ),
        note: 'بدي أعرف شو أزرع بالبلكونة.',
        status: VisitStatus.accepted,
      ),
    ];
  }

  void request({
    required String expertId,
    required String customerName,
    required DateTime day,
    required String slot,
    required Address address,
    required String note,
  }) {
    state = [
      ...state,
      Visit(
        id: 'vs${_next++}',
        expertId: expertId,
        customerName: customerName,
        day: day,
        slot: slot,
        address: address,
        note: note.trim(),
        status: VisitStatus.pending,
      ),
    ];
  }

  void setStatus(String id, VisitStatus status) => state = [
        for (final v in state)
          if (v.id == id) v.withStatus(status) else v,
      ];

  /// A slot is taken once the engineer accepted another visit in it.
  bool isTaken(String expertId, DateTime day, String slot) => state.any(
        (v) =>
            v.expertId == expertId &&
            v.status == VisitStatus.accepted &&
            v.slot == slot &&
            v.day.year == day.year &&
            v.day.month == day.month &&
            v.day.day == day.day,
      );
}

final visitsProvider =
    NotifierProvider<VisitsController, List<Visit>>(VisitsController.new);

/// Visits of the signed-in customer, or of the signed-in engineer.
final myVisitsProvider = Provider<List<Visit>>((ref) {
  final s = ref.watch(sessionProvider);
  final list = [
    for (final v in ref.watch(visitsProvider))
      if (s.role == SessionRole.expert
          ? v.expertId == s.expertId
          : v.customerName == s.name)
        v,
  ]..sort((a, b) => a.day.compareTo(b.day));
  return list;
});
