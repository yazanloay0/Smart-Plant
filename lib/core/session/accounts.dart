import '../../features/Admin/application/admins.dart';
import '../../features/delivery/application/couriers_controller.dart';
import '../../features/experts/application/experts_controller.dart';
import '../../features/vendors/application/vendors_controller.dart';
import 'session_provider.dart';

/// A staff account found by e-mail at sign-in.
class StaffAccount {
  const StaffAccount({
    required this.role,
    required this.id,
    required this.name,
    required this.password,
  });

  final SessionRole role;
  final String id;
  final String name;

  /// Demo password for that role.
  // TODO(data layer): passwords are checked by POST /auth/login.
  final String password;
}

/// Looks [email] up among admins, engineers, couriers and companies.
/// Returns null for customers (any other e-mail).
StaffAccount? findStaffAccount({
  required String email,
  required List<Expert> experts,
  required List<Courier> couriers,
  required List<Company> companies,
}) {
  final e = email.trim().toLowerCase();

  final admin = adminByEmail(e);
  if (admin != null) {
    return StaffAccount(
      role: SessionRole.admin,
      id: admin.id,
      name: admin.name,
      password: kAdminDemoPassword,
    );
  }
  for (final x in experts) {
    if (x.email == e) {
      return StaffAccount(
        role: SessionRole.expert,
        id: x.id,
        name: x.name.en,
        password: kExpertDemoPassword,
      );
    }
  }
  for (final c in couriers) {
    if (c.email == e) {
      return StaffAccount(
        role: SessionRole.courier,
        id: c.id,
        name: c.name.en,
        password: kCourierDemoPassword,
      );
    }
  }
  for (final c in companies) {
    if (c.email == e) {
      return StaffAccount(
        role: SessionRole.vendor,
        id: c.id,
        name: c.name,
        password: kVendorDemoPassword,
      );
    }
  }
  return null;
}
