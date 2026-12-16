import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';

/// Admin panel sections, in menu order.
enum AdminSection {
  dashboard,
  products,
  orders,
  delivery,
  companies,
  customers,
  reviews,
  offers,
  experts,
  messages,
  feedback,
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

/// A customer account, as the admin sees it (GET /admin/customers).
class AdminCustomer {
  const AdminCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    this.phone = '',
    this.isActive = true,
    this.orders = 0,
    this.spent = 0,
    this.googleOnly = false,
    this.joined,
    this.lastOrder,
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final String phone;

  /// False when the admin blocked the account (it can't sign in).
  final bool isActive;

  /// Orders placed (not cancelled) and money paid for delivered ones.
  final int orders;
  final double spent;

  /// Signed up with Google and has no password.
  final bool googleOnly;
  final DateTime? joined;
  final DateTime? lastOrder;

  factory AdminCustomer.fromJson(Map<String, dynamic> j) => AdminCustomer(
        id: j['id'] as String,
        name: j['name'] as String,
        email: j['email'] as String,
        city: (j['city'] as String?) ?? '',
        phone: (j['phone'] as String?) ?? '',
        isActive: j['blocked'] != true,
        orders: (j['orders'] as num?)?.toInt() ?? 0,
        spent: (j['spent'] as num?)?.toDouble() ?? 0,
        googleOnly: j['googleOnly'] == true,
        joined: DateTime.tryParse('${j['joined']}'),
        lastOrder: DateTime.tryParse('${j['lastOrder']}'),
      );

  AdminCustomer copyWith({bool? isActive}) => AdminCustomer(
        id: id,
        name: name,
        email: email,
        city: city,
        phone: phone,
        isActive: isActive ?? this.isActive,
        orders: orders,
        spent: spent,
        googleOnly: googleOnly,
        joined: joined,
        lastOrder: lastOrder,
      );
}

/// Every customer account, from the server. Empty until it loads (and for
/// accounts that may not see the list).
class CustomersController extends Notifier<List<AdminCustomer>> {
  /// True while the first load is running.
  bool loading = false;

  @override
  List<AdminCustomer> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return const [];
  }

  Future<void> load() async {
    final token = ref.read(sessionProvider).token;
    if (token == null) {
      state = const [];
      return;
    }
    loading = true;
    try {
      final rows = await apiSend('GET', '/admin/customers', token: token);
      state = [
        for (final r in (rows as List).cast<Map<String, dynamic>>())
          AdminCustomer.fromJson(r),
      ];
    } on ApiException catch (e) {
      // Not admin or engineer, or the server is down: no list.
      debugPrint('Customers: not loaded (${e.code}).');
    } finally {
      loading = false;
    }
  }

  /// Blocks or unblocks a customer; the screen updates at once and goes
  /// back if the server says no.
  Future<void> toggleActive(String id) async {
    final before = state;
    final c = state.where((c) => c.id == id).firstOrNull;
    if (c == null) return;
    state = [
      for (final x in state)
        if (x.id == id) x.copyWith(isActive: !x.isActive) else x,
    ];
    try {
      await apiSend('PATCH', '/admin/customers/$id/block',
          token: ref.read(sessionProvider).token,
          body: {'blocked': c.isActive});
    } on ApiException catch (e) {
      debugPrint('Customers: block failed (${e.code}).');
      state = before;
    }
  }
}

final customersProvider =
    NotifierProvider<CustomersController, List<AdminCustomer>>(
        CustomersController.new);
