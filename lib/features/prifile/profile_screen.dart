import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/presentation/screens/welcome_screen.dart';
import 'help_support_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: SpColors.surface,
      appBar: AppBar(
        backgroundColor: SpColors.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'My Profile',
          style: SpTypography.titleMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              color: SpColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: SpColors.hairline),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: SpColors.surface,
                  ),
                  child: const CircleAvatar(
                    radius: 44,
                    backgroundColor: SpColors.primaryFixed,
                    child: Icon(
                      Icons.person_outline,
                      size: 48,
                      color: SpColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your Name',
                  textAlign: TextAlign.center,
                  style: SpTypography.titleMd.copyWith(
                    color: SpColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'your.email@example.com',
                  textAlign: TextAlign.center,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpColors.outline,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Edit profile coming soon'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit Profile'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _sectionTitle('My Account'),
          const SizedBox(height: 10),
          _profileTile(
            icon: Icons.shopping_bag_outlined,
            title: 'My Orders',
            subtitle: 'Track your orders',
            onTap: () {},
          ),
          _profileTile(
            icon: Icons.favorite_border,
            title: 'My Favorites',
            subtitle: 'Your favorite plants',
            onTap: () {},
          ),
          _profileTile(
            icon: Icons.location_on_outlined,
            title: 'My Addresses',
            subtitle: 'Manage delivery addresses',
            onTap: () {},
          ),
          _profileTile(
            icon: Icons.eco_outlined,
            title: 'Plant Care',
            subtitle: 'Manage your plants',
            onTap: () {},
          ),
          const SizedBox(height: 20),
          _sectionTitle('General'),
          const SizedBox(height: 10),
          _profileTile(
            icon: Icons.language,
            title: l10n.language,
            subtitle: locale.languageCode == 'ar' ? l10n.arabic : l10n.english,
            onTap: () => _showLanguageSheet(context, ref),
          ),
          _profileTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'App preferences',
            onTap: () {},
          ),
          _profileTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'Get assistance',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HelpSupportScreen(),
                ),
              );
            },
          ),
          _profileTile(
            icon: Icons.logout,
            title: 'Log Out',
            subtitle: 'Sign out of your account',
            iconColor: SpColors.danger,
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const WelcomeScreen(),
                ),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SpColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  l10n.changeLanguage,
                  style: SpTypography.titleMd.copyWith(
                    color: SpColors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _languageOption(sheetContext, ref, 'en', l10n.english),
              _languageOption(sheetContext, ref, 'ar', l10n.arabic),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _languageOption(
    BuildContext context,
    WidgetRef ref,
    String code,
    String label,
  ) {
    final selected = ref.read(localeProvider).languageCode == code;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(label),
      trailing:
          selected ? const Icon(Icons.check, color: SpColors.primary) : null,
      onTap: () {
        ref.read(localeProvider.notifier).changeLocale(code);
        Navigator.of(context).pop();
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: SpTypography.labelMd.copyWith(
        color: SpColors.primary,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = SpColors.primary,
  }) {
    return Card(
      color: SpColors.surfaceContainerLowest,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SpColors.hairline),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: SpColors.primaryFixed,
          child: Icon(icon, color: iconColor, size: 21),
        ),
        title: Text(
          title,
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: SpTypography.labelMd.copyWith(
            color: SpColors.outline,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: SpColors.outlineVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}
