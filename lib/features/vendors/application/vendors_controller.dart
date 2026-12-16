import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';

/// A company (nursery, pottery, supplier) that sells through SmartPlanet.
/// Its products are the store products whose `nursery` equals [name].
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

/// Demo password for every company account.
const String kVendorDemoPassword = 'Vendor@123';

class CompaniesController extends Notifier<List<Company>> {
  int _nextId = 4;

  /// True once the companies came from the server (/companies): all of
  /// them for the admin, itself for a company.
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
    return _sample;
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
        final seeded = _sample.where((c) => c.email == email);
        final appId = seeded.isEmpty ? 'v${j['id']}' : seeded.first.id;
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
      // A company only gets itself back; keep the others for its pages.
      state = s.role == SessionRole.admin
          ? fromDb
          : [
              ...fromDb,
              for (final c in state)
                if (!fromDb.any((d) => d.id == c.id)) c,
            ];
    } on ApiException catch (e) {
      debugPrint('Companies: using built-in list (${e.code}).');
    }
  }

  static const List<Company> _sample = [
    Company(
      id: 'v1',
      name: 'GreenRoots Nursery',
      email: 'greenroots@smartplant.com',
      city: 'Nablus',
      phone: '+970 9 238 4411',
      contactName: 'Samer Odeh',
    ),
    Company(
      id: 'v2',
      name: 'Studio Ceramics',
      email: 'ceramics@smartplant.com',
      city: 'Hebron',
      phone: '+970 2 222 7788',
      contactName: 'Rania Tamimi',
    ),
    Company(
      id: 'v3',
      name: 'Jenin Olive Nursery',
      email: 'olive@smartplant.com',
      city: 'Jenin',
      phone: '+970 4 250 3399',
      contactName: 'Khaled Jarrar',
    ),
  ];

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

  /// Sign-up on the server (POST /companies/register): makes the company's
  /// account, which waits for the admin. Returns an error code or null.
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

  /// Sign-up from the "Sell on SmartPlanet" page; waits for approval.
  Company register({
    required String name,
    required String email,
    required String city,
    required String phone,
    required String contactName,
  }) {
    final company = Company(
      id: 'v${_nextId++}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      city: city.trim(),
      phone: phone.trim(),
      contactName: contactName.trim(),
      approved: false,
    );
    state = [...state, company];
    return company;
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
      load();
      return null;
    });
  }
}

final companiesProvider = NotifierProvider<CompaniesController, List<Company>>(
    CompaniesController.new);
