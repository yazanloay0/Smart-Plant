import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../my_garden/my_garden_controller.dart';
import '../orders/application/orders_controller.dart';
import '../shell/application/shell_tab_provider.dart';
import '../store/application/store_controller.dart';
import 'application/account_controllers.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import '../orders/orders_sheet.dart';
import '../shell/quick_panels.dart';
import '../auth/presentation/account_gate.dart';
import '../auth/presentation/change_password.dart';

/// Comfortable gap under the last card on phones; the shell ends the page
/// above its bottom bar.
const double _kBottomSpacing = 24;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    if (!ref.watch(sessionProvider).signedIn) {
      final ar = locale.languageCode == 'ar';
      return AccountGate(
        icon: Icons.person_outline,
        title: ar ? 'ملفك الشخصي' : 'Your profile',
        why: ar
            ? 'سجّل الدخول أو أنشئ حساباً مجانياً لعرض طلباتك وعناوينك ومفضلتك ومحادثاتك.'
            : 'Sign in or create a free account to see your orders, addresses, favourites and chats.',
      );
    }

    return ColoredBox(
      color: SpPal.paper,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: c.maxWidth >= 800 ? 40 : _kBottomSpacing,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: SpTatreezBand.subtle(cell: 2.5),
                      ),
                      const SizedBox(height: 12),
                      SpPageHeading(
                        title: l10n.profileTitle,
                        trailing: const SpLanguageButton(),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 36,
                          height: 3,
                          decoration: BoxDecoration(
                            color: SpPal.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Wide screens: me and the settings on one side,
                      // my account's pages on the other.
                      LayoutBuilder(builder: (context, box) {
                        final side = <Widget>[
                          const _ProfileCard(),
                          const SizedBox(height: 28),
                          SpSectionTitle(
                            title: l10n.profileGeneral,
                            icon: Icons.tune,
                          ),
                          const SizedBox(height: 12),
                          _TileGroup(
                            tiles: [
                              _Tile(
                                icon: Icons.language,
                                title: l10n.language,
                                subtitle: locale.languageCode == 'ar'
                                    ? l10n.arabic
                                    : l10n.english,
                                onTap: () => _showLanguageSheet(context, ref),
                              ),
                              _Tile(
                                icon: Icons.settings_outlined,
                                iconColor: SpPal.amber,
                                title: l10n.profileSettings,
                                subtitle: l10n.profileSettingsSub,
                                onTap: () => showSettings(context),
                              ),
                              if (ref.watch(sessionProvider).signedIn)
                                _Tile(
                                  key: const Key('profile-password'),
                                  icon: Icons.lock_reset,
                                  iconColor: SpPal.green,
                                  title: Localizations.localeOf(context)
                                              .languageCode ==
                                          'ar'
                                      ? 'تغيير كلمة المرور'
                                      : 'Change password',
                                  subtitle: Localizations.localeOf(context)
                                              .languageCode ==
                                          'ar'
                                      ? 'تحديث كلمة مرور حسابك'
                                      : 'Update your account password',
                                  onTap: () => showChangePassword(context),
                                ),
                              _Tile(
                                icon: Icons.help_outline,
                                title: l10n.profileHelp,
                                subtitle: l10n.profileHelpSub,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const HelpSupportScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _TileGroup(
                            tiles: [
                              _Tile(
                                key: const Key('profile-logout'),
                                icon: Icons.logout,
                                iconColor: SpPal.red,
                                titleColor: SpPal.red,
                                title: l10n.profileLogout,
                                subtitle: l10n.profileLogoutSub,
                                onTap: () {
                                  ref.read(sessionProvider.notifier).signOut();
                                  context.go(AppRoutes.welcome);
                                },
                              ),
                            ],
                          ),
                        ];
                        final main = <Widget>[
                          SpSectionTitle(
                            title: l10n.profileMyAccount,
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 12),
                          _TileGroup(
                            tiles: [
                              _Tile(
                                icon: Icons.shopping_bag_outlined,
                                title: l10n.profileMyOrders,
                                subtitle: l10n.profileMyOrdersSub,
                                onTap: () => showMyOrders(context),
                              ),
                              _Tile(
                                icon: Icons.favorite_border,
                                iconColor: SpPal.red,
                                title: l10n.profileMyFavorites,
                                subtitle: l10n.profileMyFavoritesSub,
                                onTap: () => showFavorites(context),
                              ),
                              _Tile(
                                icon: Icons.location_on_outlined,
                                title: l10n.profileMyAddresses,
                                subtitle: l10n.profileMyAddressesSub,
                                onTap: () => showAddresses(context),
                              ),
                              _Tile(
                                key: const Key('profile-experts'),
                                icon: Icons.engineering_outlined,
                                title: l10n.expertsTitle,
                                subtitle: l10n.expertsSubtitle,
                                onTap: () => context.push(AppRoutes.experts),
                              ),
                              _Tile(
                                key: const Key('profile-visits'),
                                icon: Icons.event_outlined,
                                title: l10n.visitsTitle,
                                subtitle: l10n.visitsSub,
                                onTap: () => showMyVisits(context),
                              ),
                              _Tile(
                                key: const Key('profile-chats'),
                                icon: Icons.forum_outlined,
                                iconColor: SpPal.red,
                                title: l10n.chatsTitle,
                                subtitle: l10n.chatsEmptyBody,
                                onTap: () => context.push(AppRoutes.chats),
                              ),
                              _Tile(
                                icon: Icons.eco_outlined,
                                title: l10n.profilePlantCare,
                                subtitle: l10n.profilePlantCareSub,
                                onTap: () => showSeasonal(context),
                              ),
                              _Tile(
                                key: const Key('profile-feedback'),
                                icon: Icons.support_agent_outlined,
                                iconColor: SpPal.amber,
                                title: Localizations.localeOf(context)
                                            .languageCode ==
                                        'ar'
                                    ? 'الشكاوى والملاحظات'
                                    : 'Complaints & feedback',
                                subtitle: Localizations.localeOf(context)
                                            .languageCode ==
                                        'ar'
                                    ? 'مشكلة أو اقتراح أو شكر للإدارة'
                                    : 'A problem, an idea or thanks to the team',
                                onTap: () => context.push(AppRoutes.feedback),
                              ),
                            ],
                          ),
                        ];
                        if (box.maxWidth < 900) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              side.first,
                              const SizedBox(height: 28),
                              ...main,
                              const SizedBox(height: 28),
                              ...side.skip(2),
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: (box.maxWidth * 0.38).clamp(340.0, 460.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: side,
                              ),
                            ),
                            const SizedBox(width: 28),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: main,
                              ),
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 28),
                      const SpTatreezBand.subtle(cell: 2.5),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(localeProvider).languageCode;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SpPal.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0x4D201B16)),
      ),
      builder: (sheetContext) {
        Widget option(String code, String label) {
          final selected = current == code;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  ref.read(localeProvider.notifier).changeLocale(code);
                  Navigator.of(sheetContext).pop();
                },
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: spInkCard(
                    color: selected ? SpPal.green : SpPal.card,
                    radius: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: SpTypography.labelLg.copyWith(
                            color: selected ? Colors.white : SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpTatreezBand.subtle(cell: 2),
                const SizedBox(height: 16),
                Text(
                  l10n.changeLanguage,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                option('ar', l10n.arabic),
                option('en', l10n.english),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Embroidered panel with the avatar in an arch, name, email, quick stats
/// and the edit button.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(profileProvider);
    final plants = ref.watch(gardenProvider).length;
    final orders = ref.watch(myOrdersProvider).length;
    final favorites = ref.watch(storeControllerProvider).wishlistedIds.length;

    return SpEmbroideredPanel(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        children: [
          SpAvatarArch(initials: profile.initials),
          const SizedBox(height: 14),
          Text(
            profile.name,
            textAlign: TextAlign.center,
            style: SpTypography.headlineMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  value: '$plants',
                  label: l10n.profilePlants,
                  onTap: () => ref.read(shellTabProvider.notifier).go(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  value: '$orders',
                  label: l10n.profileOrders,
                  onTap: () => showMyOrders(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  value: '$favorites',
                  label: l10n.profileFavorites,
                  onTap: () => showFavorites(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SpInkButton(
            key: const Key('profile-edit'),
            label: l10n.profileEdit,
            icon: Icons.edit_outlined,
            expand: true,
            onPressed: () => context.push(AppRoutes.editProfile),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: spInkCard(color: SpPal.stone, radius: 8, width: 1.2),
        child: Column(
          children: [
            Text(
              value,
              style: SpTypography.titleMd.copyWith(
                color: SpPal.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelSm.copyWith(color: SpPal.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One ink card holding several rows split by thin ink lines.
class _TileGroup extends StatelessWidget {
  const _TileGroup({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: SpPal.ink.withValues(alpha: 0.15),
              ),
            tiles[i],
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = SpPal.green,
    this.titleColor = SpPal.ink,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconColor;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SpIconBadge(icon: icon, color: iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SpTypography.labelLg.copyWith(
                        color: titleColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // chevron_right mirrors automatically in RTL.
              const Icon(Icons.chevron_right, color: SpPal.muted),
            ],
          ),
        ),
      ),
    );
  }
}
