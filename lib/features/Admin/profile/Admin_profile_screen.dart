import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/screens/welcome_screen.dart';
import 'admin_profile_controller.dart';

/// Admin profile page. It has no Scaffold on purpose, so it can be placed
/// inside HomeAdmin (e.g. in the Settings section) without a double app bar.
class AdminProfileScreen extends ConsumerStatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  ConsumerState<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends ConsumerState<AdminProfileScreen> {
  static const Color primary = Color(0xFF286749);
  static const Color primaryLight = Color(0xFFE6F2E9);
  static const Color background = Color(0xFFF6F8F5);
  static const Color textDark = Color(0xFF20352A);
  static const Color textMuted = Color(0xFF7A8980);
  static const Color border = Color(0xFFEDF0EC);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _storeCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(adminProfileControllerProvider);
    _nameCtrl = TextEditingController(text: s.name);
    _emailCtrl = TextEditingController(text: s.email);
    _phoneCtrl = TextEditingController(text: s.phone);
    _storeCtrl = TextEditingController(text: s.storeName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _storeCtrl.dispose();
    super.dispose();
  }

  void _resetFields(AdminProfileState s) {
    _nameCtrl.text = s.name;
    _emailCtrl.text = s.email;
    _phoneCtrl.text = s.phone;
    _storeCtrl.text = s.storeName;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(adminProfileControllerProvider.notifier).saveProfile(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
          storeName: _storeCtrl.text,
        );
  }

  void _cancel() {
    ref.read(adminProfileControllerProvider.notifier).cancelEditing();
    _resetFields(ref.read(adminProfileControllerProvider));
    _formKey.currentState?.reset();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to sign out?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> _showChangePassword() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? error;
    bool loading = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Change Password'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _passwordField(currentCtrl, 'Current password'),
                const SizedBox(height: 12),
                _passwordField(newCtrl, 'New password'),
                const SizedBox(height: 12),
                _passwordField(confirmCtrl, 'Confirm new password'),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: primary),
              onPressed: loading
                  ? null
                  : () async {
                      setLocal(() {
                        loading = true;
                        error = null;
                      });
                      final result = await ref
                          .read(adminProfileControllerProvider.notifier)
                          .changePassword(
                            current: currentCtrl.text,
                            newPassword: newCtrl.text,
                            confirm: confirmCtrl.text,
                          );
                      if (result == null) {
                        if (ctx.mounted) Navigator.pop(ctx);
                      } else {
                        setLocal(() {
                          loading = false;
                          error = result;
                        });
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );

    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Widget _passwordField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: _inputDecoration(label, Icons.lock_outline_rounded),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    OutlineInputBorder outline(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );

    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textMuted, fontSize: 13),
      prefixIcon: Icon(icon, color: primary, size: 20),
      filled: true,
      fillColor: background,
      enabledBorder: outline(border),
      disabledBorder: outline(border),
      focusedBorder: outline(primary),
      errorBorder: outline(Colors.redAccent),
      focusedErrorBorder: outline(Colors.redAccent),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminProfileControllerProvider);

    ref.listen<AdminProfileState>(adminProfileControllerProvider,
        (previous, next) {
      final msg = next.message;
      if (msg != null && msg != previous?.message) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(adminProfileControllerProvider.notifier).clearMessage();
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? 30 : 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 320, child: _buildProfileCard(state)),
                        const SizedBox(width: 20),
                        Expanded(child: _buildRightColumn(state)),
                      ],
                    )
                  : Column(
                      children: [
                        _buildProfileCard(state),
                        const SizedBox(height: 18),
                        _buildRightColumn(state),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRightColumn(AdminProfileState state) {
    return Column(
      children: [
        _buildInfoPanel(state),
        const SizedBox(height: 18),
        _buildPreferencesPanel(state),
        const SizedBox(height: 18),
        _buildSecurityPanel(),
      ],
    );
  }

  // ---------------------------------------------------------------- Profile

  Widget _buildProfileCard(AdminProfileState state) {
    return _panel(
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: primaryLight,
                child: Icon(Icons.person_rounded, size: 54, color: primary),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Photo upload coming soon'),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            state.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            state.email,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_user_rounded,
                    size: 15, color: primary),
                const SizedBox(width: 6),
                Text(
                  state.role,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: border, height: 1),
          const SizedBox(height: 16),
          _miniInfo(Icons.storefront_rounded, 'Store', state.storeName),
          const SizedBox(height: 12),
          _miniInfo(Icons.phone_outlined, 'Phone', state.phone),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: textMuted, fontSize: 11)),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ Info panel

  Widget _buildInfoPanel(AdminProfileState state) {
    final editing = state.isEditing;

    return _panel(
      title: 'Personal Information',
      trailing: editing
          ? null
          : TextButton.icon(
              onPressed: () => ref
                  .read(adminProfileControllerProvider.notifier)
                  .startEditing(),
              icon: const Icon(Icons.edit_outlined, size: 16, color: primary),
              label: const Text('Edit', style: TextStyle(color: primary)),
            ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, c) {
                final twoCols = c.maxWidth >= 520;
                final fields = [
                  _field(_nameCtrl, 'Full name', Icons.person_outline_rounded,
                      editing, (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  }),
                  _field(_emailCtrl, 'Email', Icons.email_outlined, editing,
                      (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return 'Email is required';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  }, keyboard: TextInputType.emailAddress),
                  _field(_phoneCtrl, 'Phone', Icons.phone_outlined, editing,
                      (v) {
                    if (v == null || v.trim().length < 7) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  }, keyboard: TextInputType.phone),
                  _field(_storeCtrl, 'Store name', Icons.storefront_outlined,
                      editing, (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Store name is required';
                    }
                    return null;
                  }),
                ];

                if (!twoCols) {
                  return Column(
                    children: [
                      for (final f in fields) ...[
                        f,
                        const SizedBox(height: 14),
                      ],
                    ],
                  );
                }

                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[0]),
                        const SizedBox(width: 14),
                        Expanded(child: fields[1]),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[2]),
                        const SizedBox(width: 14),
                        Expanded(child: fields[3]),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                );
              },
            ),
            if (editing)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: state.isSaving ? null : _cancel,
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: textMuted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: state.isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: state.isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Save Changes'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon,
    bool enabled,
    String? Function(String?) validator, {
    TextInputType? keyboard,
  }) {
    return TextFormField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: keyboard,
      validator: validator,
      style: const TextStyle(color: textDark, fontSize: 14),
      decoration: _inputDecoration(label, icon),
    );
  }

  // ------------------------------------------------------- Preferences panel

  Widget _buildPreferencesPanel(AdminProfileState state) {
    final notifier = ref.read(adminProfileControllerProvider.notifier);

    return _panel(
      title: 'Notifications',
      child: Column(
        children: [
          _switchTile(
            icon: Icons.shopping_bag_outlined,
            title: 'New order alerts',
            subtitle: 'Get notified when a customer places an order',
            value: state.orderNotifications,
            onChanged: notifier.toggleOrderNotifications,
          ),
          const Divider(color: border, height: 22),
          _switchTile(
            icon: Icons.inventory_2_outlined,
            title: 'Low stock alerts',
            subtitle: 'Warn me when a product stock is 5 or less',
            value: state.stockAlerts,
            onChanged: notifier.toggleStockAlerts,
          ),
          const Divider(color: border, height: 22),
          _switchTile(
            icon: Icons.bar_chart_rounded,
            title: 'Weekly email report',
            subtitle: 'Receive a sales summary every week',
            value: state.emailReports,
            onChanged: notifier.toggleEmailReports,
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: primary,
        ),
      ],
    );
  }

  // ---------------------------------------------------------- Security panel

  Widget _buildSecurityPanel() {
    return _panel(
      title: 'Security',
      child: InkWell(
        onTap: _showChangePassword,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lock_reset_rounded, color: primary),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Change password',
                      style: TextStyle(
                        color: textDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Update your admin account password',
                      style: TextStyle(color: textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: textMuted,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ Panel

  Widget _panel({
    String? title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
            const SizedBox(height: 18),
          ],
          child,
        ],
      ),
    );
  }
}
