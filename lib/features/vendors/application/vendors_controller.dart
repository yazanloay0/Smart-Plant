import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final String phone;
  final String contactName;

  /// New companies wait for an admin before they can list products.
  final bool approved;

  Company copyWith({bool? approved}) => Company(
        id: id,
        name: name,
        email: email,
        city: city,
        phone: phone,
        contactName: contactName,
        approved: approved ?? this.approved,
      );
}

/// SmartPlanet keeps this share of every sale of a company's products.
const double kCommissionRate = 0.10;

/// Demo password for every company account.
const String kVendorDemoPassword = 'Vendor@123';

class CompaniesController extends Notifier<List<Company>> {
  int _nextId = 4;

  // TODO(data layer): GET /companies.
  @override
  List<Company> build() => const [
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

  void setApproved(String id, bool value) => state = [
        for (final c in state)
          if (c.id == id) c.copyWith(approved: value) else c,
      ];
}

final companiesProvider = NotifierProvider<CompaniesController, List<Company>>(
    CompaniesController.new);
