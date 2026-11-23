import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Admin panel sections, in menu order.
enum AdminSection {
  dashboard,
  products,
  orders,
  delivery,
  companies,
  customers,
  experts,
  messages,
  settings,
}

class AdminSectionController extends Notifier<AdminSection> {
  @override
  AdminSection build() => AdminSection.dashboard;

  void go(AdminSection section) => state = section;
}

final adminSectionProvider =
    NotifierProvider<AdminSectionController, AdminSection>(
        AdminSectionController.new);

class AdminCustomer {
  const AdminCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final bool isActive;

  AdminCustomer copyWith({bool? isActive}) => AdminCustomer(
        id: id,
        name: name,
        email: email,
        city: city,
        isActive: isActive ?? this.isActive,
      );
}

class CustomersController extends Notifier<List<AdminCustomer>> {
  // TODO(data layer): GET /admin/customers.
  @override
  List<AdminCustomer> build() => const [
        AdminCustomer(
          id: 'U001',
          name: 'Elena Haddad',
          email: 'elena@smartplanet.app',
          city: 'Nablus',
        ),
        AdminCustomer(
          id: 'U002',
          name: 'Omar Khaled',
          email: 'omar@example.com',
          city: 'Jenin',
        ),
        AdminCustomer(
          id: 'U003',
          name: 'Lina Saleh',
          email: 'lina@example.com',
          city: 'Bethlehem',
        ),
        AdminCustomer(
          id: 'U004',
          name: 'Adam Nasser',
          email: 'adam@example.com',
          city: 'Ramallah',
          isActive: false,
        ),
      ];

  void toggleActive(String id) => state = [
        for (final c in state)
          if (c.id == id) c.copyWith(isActive: !c.isActive) else c,
      ];
}

final customersProvider =
    NotifierProvider<CustomersController, List<AdminCustomer>>(
        CustomersController.new);
