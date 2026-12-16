/// An administrator account.
class AdminAccount {
  const AdminAccount({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;
}

/// Demo password for both admin accounts.
const String kAdminDemoPassword = 'Admin@123';

// TODO(data layer): admins come from the users table with role=admin.
const List<AdminAccount> kAdmins = [
  AdminAccount(id: 'ad1', name: 'Ahmad Al-Jabi', email: 'ahmad@smartplant.com'),
  AdminAccount(id: 'ad2', name: 'Yazan Fallah', email: 'yazan@smartplant.com'),
];

AdminAccount? adminByEmail(String email) {
  final e = email.trim().toLowerCase();
  for (final a in kAdmins) {
    if (a.email == e) return a;
  }
  return null;
}
