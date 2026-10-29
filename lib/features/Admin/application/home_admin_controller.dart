import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AdminOrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
}

class AdminOrder {
  const AdminOrder({
    required this.id,
    required this.customer,
    required this.date,
    required this.total,
    required this.status,
  });

  final String id;
  final String customer;
  final String date;
  final double total;
  final AdminOrderStatus status;

  AdminOrder copyWith({AdminOrderStatus? status}) {
    return AdminOrder(
      id: id,
      customer: customer,
      date: date,
      total: total,
      status: status ?? this.status,
    );
  }
}

class AdminProduct {
  const AdminProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final int stock;
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final bool isActive;

  AdminUser copyWith({bool? isActive}) {
    return AdminUser(
      id: id,
      name: name,
      email: email,
      isActive: isActive ?? this.isActive,
    );
  }
}

class HomeAdminState {
  const HomeAdminState({
    required this.products,
    required this.orders,
    required this.users,
    this.selectedSection = 0,
  });

  final List<AdminProduct> products;
  final List<AdminOrder> orders;
  final List<AdminUser> users;
  final int selectedSection;

  int get totalProducts => products.length;

  int get totalOrders => orders.length;

  int get totalUsers => users.length;

  int get lowStockCount =>
      products.where((product) => product.stock <= 5).length;

  double get totalSales => orders
      .where((order) => order.status == AdminOrderStatus.delivered)
      .fold(0.0, (sum, order) => sum + order.total);

  int get pendingOrders =>
      orders.where((order) => order.status == AdminOrderStatus.pending).length;

  HomeAdminState copyWith({
    List<AdminProduct>? products,
    List<AdminOrder>? orders,
    List<AdminUser>? users,
    int? selectedSection,
  }) {
    return HomeAdminState(
      products: products ?? this.products,
      orders: orders ?? this.orders,
      users: users ?? this.users,
      selectedSection: selectedSection ?? this.selectedSection,
    );
  }
}

class HomeAdminController extends StateNotifier<HomeAdminState> {
  HomeAdminController()
      : super(
          const HomeAdminState(
            products: [
              AdminProduct(
                id: 'P001',
                name: 'Monstera Deliciosa',
                category: 'Indoor Plants',
                price: 34,
                stock: 12,
              ),
              AdminProduct(
                id: 'P002',
                name: 'ZZ Plant',
                category: 'Low Light',
                price: 28,
                stock: 4,
              ),
              AdminProduct(
                id: 'P003',
                name: 'Snake Plant',
                category: 'Indoor Plants',
                price: 25,
                stock: 3,
              ),
              AdminProduct(
                id: 'P004',
                name: 'Peace Lily',
                category: 'Air Purifying',
                price: 22,
                stock: 9,
              ),
            ],
            orders: [
              AdminOrder(
                id: 'SP-1042',
                customer: 'Sarah Ahmed',
                date: 'Today',
                total: 62,
                status: AdminOrderStatus.pending,
              ),
              AdminOrder(
                id: 'SP-1041',
                customer: 'Omar Khaled',
                date: 'Today',
                total: 34,
                status: AdminOrderStatus.processing,
              ),
              AdminOrder(
                id: 'SP-1040',
                customer: 'Lina Saleh',
                date: 'Yesterday',
                total: 53,
                status: AdminOrderStatus.delivered,
              ),
              AdminOrder(
                id: 'SP-1039',
                customer: 'Adam Nasser',
                date: 'Yesterday',
                total: 28,
                status: AdminOrderStatus.shipped,
              ),
            ],
            users: [
              AdminUser(
                id: 'U001',
                name: 'Sarah Ahmed',
                email: 'sarah@example.com',
              ),
              AdminUser(
                id: 'U002',
                name: 'Omar Khaled',
                email: 'omar@example.com',
              ),
              AdminUser(
                id: 'U003',
                name: 'Lina Saleh',
                email: 'lina@example.com',
              ),
              AdminUser(
                id: 'U004',
                name: 'Adam Nasser',
                email: 'adam@example.com',
              ),
            ],
          ),
        );

  void selectSection(int index) {
    state = state.copyWith(selectedSection: index);
  }

  void updateOrderStatus(
    String orderId,
    AdminOrderStatus status,
  ) {
    final updatedOrders = state.orders.map((order) {
      if (order.id == orderId) {
        return order.copyWith(status: status);
      }
      return order;
    }).toList();

    state = state.copyWith(orders: updatedOrders);
  }

  void addProduct({
    required String name,
    required String category,
    required double price,
    required int stock,
  }) {
    final product = AdminProduct(
      id: 'P${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: category,
      price: price,
      stock: stock,
    );

    state = state.copyWith(
      products: [...state.products, product],
    );
  }

  void deleteProduct(String productId) {
    state = state.copyWith(
      products:
          state.products.where((product) => product.id != productId).toList(),
    );
  }

  void toggleUserStatus(String userId) {
    final updatedUsers = state.users.map((user) {
      if (user.id == userId) {
        return user.copyWith(isActive: !user.isActive);
      }
      return user;
    }).toList();

    state = state.copyWith(users: updatedUsers);
  }
}

final homeAdminControllerProvider =
    StateNotifierProvider<HomeAdminController, HomeAdminState>(
  (ref) => HomeAdminController(),
);
