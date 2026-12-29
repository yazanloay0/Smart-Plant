import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../../../core/api/api_client.dart';
import '../../../core/api/server_status.dart';
import '../../../core/session/session_provider.dart';

class Company {
  const Company({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.phone,
    required this.contactName,
    this.approved = true,
    this.logo,
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final String phone;
  final String contactName;

  /// New companies wait for an admin before they can list products.
  final bool approved;

  /// Logo photo ('/uploads/...'), or null.
  final String? logo;

  Company copyWith({bool? approved, String? logo}) => Company(
        id: id,
        name: name,
        email: email,
        city: city,
        phone: phone,
        contactName: contactName,
        approved: approved ?? this.approved,
        logo: logo ?? this.logo,
      );
}

/// SmartPlanet keeps this share of every sale of a company's products.
const double kCommissionRate = 0.10;

/// App ids fixed by email; every other company is 'v<server id>'.
const Map<String, String> kCompanyAppIds = {
  'greenroots@smartplant.com': 'v1',
  'ceramics@smartplant.com': 'v2',
  'olive@smartplant.com': 'v3',
};

class CompaniesController extends Notifier<List<Company>> {
  bool fromServer = false;

  /// App id ('v1') -> companies.id on the server.
  final Map<String, String> _serverIds = {};

  String? get _token => ref.read(sessionProvider).token;

  @override
  List<Company> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return const [];
  }

  Future<void> load() async {
    final s = ref.read(sessionProvider);
    if (s.token == null ||
        (s.role != SessionRole.admin && s.role != SessionRole.vendor)) {
      return;
    }
    try {
      final rows = await apiSend('GET', '/companies', token: s.token) as List;
      final fromDb = <Company>[];
      for (final j in rows.cast<Map<String, dynamic>>()) {
        final email = (j['email'] as String?) ?? '';
        final appId = kCompanyAppIds[email] ?? 'v${j['id']}';
        _serverIds[appId] = j['id'] as String;
        fromDb.add(Company(
          id: appId,
          name: j['name'] as String,
          email: email,
          city: j['city'] as String? ?? '',
          phone: j['phone'] as String? ?? '',
          contactName: j['contactName'] as String? ?? '',
          approved: j['approved'] as bool,
          logo: j['logo'] as String?,
        ));
      }
      fromServer = true;
      state = fromDb;
    } on ApiException catch (e) {
      debugPrint('Companies: not loaded (${e.code}).');
    }
  }

  /// Uploads [bytes] as the company's logo. Returns an error code, or null.
  Future<String?> setLogo(String id, List<int> bytes) async {
    final token = _token;
    final serverId = _serverIds[id];
    if (token == null || serverId == null) return 'offline';
    try {
      final url = await apiUploadPhoto(token, bytes);
      await apiSend('PUT', '/companies/$serverId/logo',
          token: token, body: {'url': url});
      state = [
        for (final c in state) c.id == id ? c.copyWith(logo: url) : c,
      ];
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  Company? byId(String? id) {
    for (final c in state) {
      if (c.id == id) return c;
    }
    return null;
  }

  Company? byEmail(String email) {
    final e = email.trim().toLowerCase();
    for (final c in state) {
      if (c.email == e) return c;
    }
    return null;
  }

  Future<String?> registerOnline({
    required String name,
    required String email,
    required String password,
    required String city,
    required String phone,
    required String contactName,
    required double lat,
    required double lng,
  }) async {
    try {
      await apiSend('POST', '/companies/register', body: {
        'lat': lat,
        'lng': lng,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'city': city.trim(),
        'phone': phone.trim(),
        'contactName': contactName.trim(),
      });
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  void setApproved(String id, bool value) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(approved: value) else c,
    ];
    final sid = _serverIds[id];
    if (!fromServer || sid == null || _token == null) return;
    apiSend('PATCH', '/companies/$sid',
        token: _token, body: {'approved': value}).catchError((Object e) {
      debugPrint('Companies: approval not saved ($e), reloading.');
      noteUnsaved();
      load();
      return null;
    });
  }
}

final companiesProvider = NotifierProvider<CompaniesController, List<Company>>(
    CompaniesController.new);
