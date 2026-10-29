import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminProfileState {
  const AdminProfileState({
    this.name = 'Admin',
    this.email = 'admin@smartplant.com',
    this.phone = '+970 599 000 000',
    this.storeName = 'SmartPlant Nursery',
    this.role = 'Store Administrator',
    this.isEditing = false,
    this.isSaving = false,
    this.orderNotifications = true,
    this.stockAlerts = true,
    this.emailReports = false,
    this.message,
  });

  final String name;
  final String email;
  final String phone;
  final String storeName;
  final String role;
  final bool isEditing;
  final bool isSaving;
  final bool orderNotifications;
  final bool stockAlerts;
  final bool emailReports;

  /// One-shot message shown by the screen as a SnackBar.
  final String? message;

  AdminProfileState copyWith({
    String? name,
    String? email,
    String? phone,
    String? storeName,
    String? role,
    bool? isEditing,
    bool? isSaving,
    bool? orderNotifications,
    bool? stockAlerts,
    bool? emailReports,
    String? message,
    bool clearMessage = false,
  }) {
    return AdminProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      storeName: storeName ?? this.storeName,
      role: role ?? this.role,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      orderNotifications: orderNotifications ?? this.orderNotifications,
      stockAlerts: stockAlerts ?? this.stockAlerts,
      emailReports: emailReports ?? this.emailReports,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

class AdminProfileController extends StateNotifier<AdminProfileState> {
  AdminProfileController() : super(const AdminProfileState());

  void startEditing() {
    state = state.copyWith(isEditing: true);
  }

  void cancelEditing() {
    state = state.copyWith(isEditing: false);
  }

  Future<void> saveProfile({
    required String name,
    required String email,
    required String phone,
    required String storeName,
  }) async {
    state = state.copyWith(isSaving: true);

    // TODO: replace with the real API / Firebase call.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    state = state.copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      storeName: storeName.trim(),
      isEditing: false,
      isSaving: false,
      message: 'Profile updated successfully',
    );
  }

  /// Returns null on success, or an error message.
  Future<String?> changePassword({
    required String current,
    required String newPassword,
    required String confirm,
  }) async {
    if (current.isEmpty) return 'Enter your current password';
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters';
    }
    if (newPassword != confirm) return 'Passwords do not match';
    if (newPassword == current) {
      return 'New password must be different from the current one';
    }

    // TODO: replace with the real API / Firebase call.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    state = state.copyWith(message: 'Password changed successfully');
    return null;
  }

  void toggleOrderNotifications(bool value) {
    state = state.copyWith(orderNotifications: value);
  }

  void toggleStockAlerts(bool value) {
    state = state.copyWith(stockAlerts: value);
  }

  void toggleEmailReports(bool value) {
    state = state.copyWith(emailReports: value);
  }

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }
}

final adminProfileControllerProvider =
    StateNotifierProvider<AdminProfileController, AdminProfileState>(
  (ref) => AdminProfileController(),
);
