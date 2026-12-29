import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/session/session_provider.dart';
import '../../profile/application/account_controllers.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../../../core/api/api_client.dart';
import '../../../core/api/server_status.dart';
import 'experts_controller.dart';

enum VisitStatus { pending, accepted, declined, done }

const List<String> kAllVisitSlots = [
  '07:00 – 09:00',
  '09:00 – 11:00',
  '11:00 – 13:00',
  '13:00 – 15:00',
  '15:00 – 17:00',
  '17:00 – 19:00',
  '19:00 – 21:00',
];

/// Hours a new engineer works until they change them.
const List<String> kDefaultVisitSlots = [
  '09:00 – 11:00',
  '11:00 – 13:00',
  '13:00 – 15:00',
  '15:00 – 17:00',
];

/// Saturday to Thursday ([DateTime.weekday] numbers); Friday off.
const List<int> kDefaultWorkDays = [1, 2, 3, 4, 6, 7];

/// What the engineer found and advised, written when closing the visit.
class VisitReport {
  const VisitReport({
    this.diagnosis = '',
    this.steps = '',
    this.products = const [],
    this.followUp,
  });

  final String diagnosis;

  /// One step per line.
  final String steps;

  /// Store product ids the engineer recommends.
  final List<String> products;

  /// When the engineer wants to come back (date only).
  final DateTime? followUp;

  List<String> get stepList => [
        for (final l in steps.split('\n'))
          if (l.trim().isNotEmpty) l.trim(),
      ];

  static VisitReport? fromJson(Object? j) {
    if (j is! Map<String, dynamic>) return null;
    final f = j['followUp'] as String?;
    return VisitReport(
      diagnosis: j['diagnosis'] as String? ?? '',
      steps: j['steps'] as String? ?? '',
      products: [for (final p in (j['products'] as List? ?? const [])) '$p'],
      followUp: f == null ? null : DateTime.parse(f),
    );
  }

  Map<String, dynamic> toJson() {
    String two(int n) => n.toString().padLeft(2, '0');
    final f = followUp;
    return {
      'diagnosis': diagnosis.trim(),
      'steps': steps.trim(),
      'products': products,
      'followUp': f == null ? null : '${f.year}-${two(f.month)}-${two(f.day)}',
    };
  }
}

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
    this.report,
    this.createdAt,
  });

  final VisitReport? report;
  final DateTime? createdAt;

  final String id;
  final String expertId;
  final String customerName;

  /// Date only (time is in [slot]).
  final DateTime day;
  final String slot;
  final Address address;
  final String note;
  final VisitStatus status;

  /// When its two hours are over.
  DateTime get end {
    final m = RegExp(r'(\d{1,2}):(\d{2})\s*$').firstMatch(slot);
    return m == null
        ? DateTime(day.year, day.month, day.day + 1)
        : DateTime(day.year, day.month, day.day, int.parse(m.group(1)!),
            int.parse(m.group(2)!));
  }

  bool get isPast => !DateTime.now().isBefore(end);

  /// Asked for, but the time went by without an answer.
  bool get expired => status == VisitStatus.pending && isPast;

  Visit withStatus(VisitStatus s, {VisitReport? report}) => Visit(
        id: id,
        expertId: expertId,
        customerName: customerName,
        day: day,
        slot: slot,
        address: address,
        note: note,
        status: s,
        report: report ?? this.report,
        createdAt: createdAt,
      );
}

class VisitsController extends Notifier<List<Visit>> {
  /// True once the visits came from the server (/visits).
  bool fromServer = false;

  String? get _token => ref.read(sessionProvider).token;
  bool get _online => fromServer && _token != null;

  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      await ref.read(expertsProvider.notifier).ready();
      final rows = await apiSend('GET', '/visits', token: token) as List;
      fromServer = true;
      state = [for (final r in rows) _fromJson(r as Map<String, dynamic>)];
    } on ApiException catch (e) {
      debugPrint('Visits: not loaded (${e.code}).');
    }
  }

  Visit _fromJson(Map<String, dynamic> j) {
    final a = j['address'] as Map<String, dynamic>;
    final d = DateTime.parse(j['day'] as String).toLocal();
    return Visit(
      id: j['id'] as String,
      expertId:
          ref.read(expertsProvider.notifier).appIdFor(j['expertId'] as String),
      customerName: j['customerName'] as String,
      day: DateTime(d.year, d.month, d.day),
      slot: j['slot'] as String,
      address: Address(
        id: '',
        label: a['label'] as String? ?? 'Home',
        city: a['city'] as String,
        street: a['street'] as String,
        phone: a['phone'] as String,
        location: a['lat'] == null || a['lng'] == null
            ? null
            : LatLng(
                (a['lat'] as num).toDouble(), (a['lng'] as num).toDouble()),
      ),
      note: j['note'] as String? ?? '',
      status: VisitStatus.values.byName(j['status'] as String),
      report: VisitReport.fromJson(j['report']),
      createdAt: j['createdAt'] == null
          ? null
          : DateTime.parse(j['createdAt'] as String).toLocal(),
    );
  }

  @override
  List<Visit> build() {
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
    return <Visit>[];
  }

  /// Asks for a visit. Returns an error code, or null when booked.
  Future<String?> request({
    required String expertId,
    required DateTime day,
    required String slot,
    required Address address,
    required String note,
  }) async {
    final token = _token;
    if (token == null) return 'no_token';
    final sid = ref.read(expertsProvider.notifier).serverIdOf(expertId);
    if (sid == null) return 'network';
    String two(int n) => n.toString().padLeft(2, '0');
    try {
      await apiSend('POST', '/visits', token: token, body: {
        'expertId': sid,
        'day': '${day.year}-${two(day.month)}-${two(day.day)}',
        'slot': slot,
        'note': note.trim(),
        'address': {
          'label': address.label,
          'city': address.city,
          'street': address.street,
          'phone': address.phone,
          'lat': address.point.latitude,
          'lng': address.point.longitude,
        },
      });
    } on ApiException catch (e) {
      return e.code;
    }
    await load();
    return null;
  }

  void setStatus(String id, VisitStatus status) {
    state = [
      for (final v in state)
        if (v.id == id) v.withStatus(status) else v,
    ];
    if (!_online) return;
    apiSend('PATCH', '/visits/$id',
        token: _token, body: {'status': status.name}).catchError((Object e) {
      debugPrint('Visits: not saved ($e), reloading.');
      noteUnsaved();
      load();
      return null;
    });
  }

  /// Closes the visit with the engineer's report.
  Future<void> finish(String id, VisitReport report) async {
    state = [
      for (final v in state)
        if (v.id == id) v.withStatus(VisitStatus.done, report: report) else v,
    ];
    if (!_online) return;
    try {
      await apiSend('PATCH', '/visits/$id',
          token: _token, body: {'status': 'done', 'report': report.toJson()});
    } on ApiException catch (e) {
      debugPrint('Visits: report not saved (${e.code}).');
      await load();
      rethrow;
    }
  }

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

String visitDayKey(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

final expertBusyProvider =
    FutureProvider.family<Map<String, String>, String>((ref, expertId) async {
  ref.watch(visitsProvider);
  final sid = ref.read(expertsProvider.notifier).serverIdOf(expertId) ??
      (expertId.startsWith('e') ? expertId.substring(1) : expertId);
  try {
    final rows = await apiSend('GET', '/experts/$sid/busy') as List;
    return {
      for (final r in rows.cast<Map<String, dynamic>>())
        '${r['day']}|${r['slot']}': r['kind'] as String,
    };
  } on ApiException {
    return const {};
  }
});

/// The signed-in engineer closes or opens one of their slots.
Future<void> setSlotBlocked(
  WidgetRef ref,
  String expertId,
  DateTime day,
  String slot,
  bool blocked,
) async {
  final token = ref.read(sessionProvider).token;
  if (token == null) return;
  await apiSend('PUT', '/experts/me/blocked', token: token, body: {
    'day': visitDayKey(day),
    'slot': slot,
    'blocked': blocked,
  });
  ref.invalidate(expertBusyProvider(expertId));
}
