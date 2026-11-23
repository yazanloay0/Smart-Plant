import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../experts/application/chat_controller.dart';
import '../experts/application/experts_controller.dart';
import '../experts/chats_screen.dart';
import '../experts/experts_screen.dart';
import '../orders/application/orders_controller.dart';
import '../orders/orders_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../store/application/store_controller.dart';
import '../vendors/application/vendors_controller.dart';
import 'admin_delivery_sections.dart';
import 'application/admins.dart';
import 'application/home_admin_controller.dart';

const double _kWide = 900;

/// Admin panel: dashboard, products, orders, customers, experts, messages
/// and settings. Sidebar on wide screens, section chips on phones.
class HomeAdmin extends ConsumerWidget {
  const HomeAdmin({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session.role != SessionRole.admin) {
      // Only the admin account may open the panel.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }

    final section = ref.watch(adminSectionProvider);

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= _kWide;
        final content = _SectionBody(section: section);

        return Scaffold(
          backgroundColor: SpPal.paper,
          body: SafeArea(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(width: 256, child: _Sidebar()),
                      Expanded(child: content),
                    ],
                  )
                : Column(
                    children: [
                      const SpTatreezBand.subtle(cell: 2.5),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
                        child: Row(
                          children: [
                            const SpBrandMark(height: 32),
                            const Spacer(),
                            const SpLanguageButton(),
                            IconButton(
                              tooltip: AppLocalizations.of(context)!.logout,
                              onPressed: () => _logout(context, ref),
                              icon: const Icon(Icons.logout, color: SpPal.red),
                            ),
                          ],
                        ),
                      ),
                      const _SectionChips(),
                      Expanded(child: content),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

void _logout(BuildContext context, WidgetRef ref) {
  ref.read(sessionProvider.notifier).signOut();
  ref.read(adminSectionProvider.notifier).go(AdminSection.dashboard);
  context.go(AppRoutes.welcome);
}

({String label, IconData icon}) _sectionInfo(
  AppLocalizations l10n,
  AdminSection s,
) =>
    switch (s) {
      AdminSection.dashboard => (
          label: l10n.adminDashboard,
          icon: Icons.grid_view_rounded
        ),
      AdminSection.products => (
          label: l10n.adminProducts,
          icon: Icons.local_florist_outlined
        ),
      AdminSection.orders => (
          label: l10n.adminOrders,
          icon: Icons.receipt_long_outlined
        ),
      AdminSection.delivery => (
          label: l10n.adminDelivery,
          icon: Icons.local_shipping_outlined
        ),
      AdminSection.companies => (
          label: l10n.adminCompanies,
          icon: Icons.storefront_outlined
        ),
      AdminSection.customers => (
          label: l10n.adminCustomers,
          icon: Icons.people_outline
        ),
      AdminSection.experts => (
          label: l10n.adminExperts,
          icon: Icons.engineering_outlined
        ),
      AdminSection.messages => (
          label: l10n.adminMessages,
          icon: Icons.forum_outlined
        ),
      AdminSection.settings => (
          label: l10n.adminSettings,
          icon: Icons.settings_outlined
        ),
    };

/// Small red count shown next to a section that needs attention.
int _badgeFor(WidgetRef ref, AdminSection s) => switch (s) {
      AdminSection.orders => ref
          .watch(ordersProvider)
          .where((o) => o.status == OrderStatus.processing)
          .length,
      AdminSection.experts =>
        ref.watch(expertsProvider).where((e) => !e.approved).length,
      AdminSection.messages => ref.watch(myUnreadChatsProvider),
      AdminSection.delivery =>
        ref.watch(ordersProvider).where((o) => o.needsCourier).length,
      AdminSection.companies =>
        ref.watch(companiesProvider).where((c) => !c.approved).length +
            ref
                .watch(storeControllerProvider)
                .products
                .where((p) => !p.approved)
                .length,
      AdminSection.products => ref
          .watch(storeControllerProvider)
          .products
          .where((p) => p.stock <= 5)
          .length,
      _ => 0,
    };

class _Sidebar extends ConsumerWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(adminSectionProvider);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: SpPal.card,
        border: BorderDirectional(
          end: BorderSide(color: kSpLine),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: SpBrandMark(height: 42),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.adminEyebrow,
                    style: SpTypography.labelSm.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.adminSignedInAs(ref.watch(sessionProvider).name),
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const SpTatreezBand.subtle(cell: 2),
            const SizedBox(height: 16),
            for (final s in AdminSection.values)
              _SidebarTile(
                section: s,
                selected: s == current,
                badge: _badgeFor(ref, s),
              ),
            const SizedBox(height: 18),
            const SpTatreezBand.subtle(cell: 2),
            const SizedBox(height: 12),
            Row(
              children: [
                const SpLanguageButton(),
                const Spacer(),
                IconButton(
                  key: const Key('admin-logout'),
                  tooltip: l10n.logout,
                  onPressed: () => _logout(context, ref),
                  icon: const Icon(Icons.logout, color: SpPal.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends ConsumerWidget {
  const _SidebarTile({
    required this.section,
    required this.selected,
    required this.badge,
  });

  final AdminSection section;
  final bool selected;
  final int badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = _sectionInfo(AppLocalizations.of(context)!, section);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        key: Key('admin-nav-${section.name}'),
        onTap: () => ref.read(adminSectionProvider.notifier).go(section),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? SpPal.green : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? SpPal.ink : Colors.transparent,
              width: 1.3,
            ),
            boxShadow: selected ? spHardShadow(context, 3) : null,
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected ? SpPal.card : SpPal.stone,
                  shape: BoxShape.circle,
                  border: Border.all(color: kSpLine),
                ),
                child: Icon(
                  info.icon,
                  size: 18,
                  color: selected ? SpPal.green : SpPal.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  info.label,
                  style: SpTypography.bodyMd.copyWith(
                    color: selected ? Colors.white : SpPal.ink,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (badge > 0) _CountBadge(count: badge),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: SpPal.red,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kSpLine),
      ),
      child: Text(
        '$count',
        style: SpTypography.labelSm.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SectionChips extends ConsumerWidget {
  const _SectionChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(adminSectionProvider);

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        children: [
          for (final s in AdminSection.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InkWell(
                key: Key('admin-chip-${s.name}'),
                onTap: () => ref.read(adminSectionProvider.notifier).go(s),
                borderRadius: BorderRadius.circular(8),
                child: Ink(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: spInkCard(
                    color: s == current ? SpPal.green : SpPal.card,
                    radius: 8,
                    width: 1.2,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _sectionInfo(l10n, s).icon,
                        size: 16,
                        color: s == current ? Colors.white : SpPal.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _sectionInfo(l10n, s).label,
                        style: SpTypography.labelMd.copyWith(
                          color: s == current ? Colors.white : SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_badgeFor(ref, s) > 0) ...[
                        const SizedBox(width: 6),
                        _CountBadge(count: _badgeFor(ref, s)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scrolling page body with the section heading on top.
class _SectionBody extends ConsumerWidget {
  const _SectionBody({required this.section});

  final AdminSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final (Widget body, Widget? action) = switch (section) {
      AdminSection.dashboard => (const _Dashboard(), null),
      AdminSection.products => (
          const _Products(),
          SpInkButton(
            key: const Key('admin-add-product'),
            label: l10n.adminAddProduct,
            icon: Icons.add,
            onPressed: () => showProductEditor(context, ref, null),
          ),
        ),
      AdminSection.orders => (const _Orders(), null),
      AdminSection.delivery => (const AdminDeliverySection(), null),
      AdminSection.companies => (const AdminCompaniesSection(), null),
      AdminSection.customers => (const _Customers(), null),
      AdminSection.experts => (const _Experts(), null),
      AdminSection.messages => (const _Messages(), null),
      AdminSection.settings => (const _Settings(), null),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpPageHeading(
                title: _sectionInfo(l10n, section).label,
                trailing: action,
                pattern: SpTatreezPattern.diamond,
              ),
              const SizedBox(height: 20),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Dashboard ─────────────────────────────

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final orders = ref.watch(ordersProvider);
    final products = ref.watch(storeControllerProvider).products;
    final experts = ref.watch(expertsProvider);
    final unread = ref.watch(myUnreadChatsProvider);
    final go = ref.read(adminSectionProvider.notifier).go;

    final revenue = orders
        .where((o) => o.status == OrderStatus.delivered)
        .fold(0.0, (s, o) => s + o.total);
    final open = orders.where((o) => o.status == OrderStatus.processing).length;
    final low = [
      for (final p in products)
        if (p.stock <= 5) p,
    ];
    final pending = [
      for (final e in experts)
        if (!e.approved) e,
    ];

    final stats = [
      (
        Icons.payments_outlined,
        SpPal.green,
        formatPrice(revenue),
        l10n.adminRevenue,
        AdminSection.orders
      ),
      (
        Icons.receipt_long_outlined,
        SpPal.amber,
        '$open',
        l10n.adminOpenOrders,
        AdminSection.orders
      ),
      (
        Icons.inventory_2_outlined,
        SpPal.red,
        '${low.length}',
        l10n.adminLowStock,
        AdminSection.products
      ),
      (
        Icons.how_to_reg_outlined,
        SpPal.green,
        '${pending.length}',
        l10n.adminPendingExperts,
        AdminSection.experts
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 700 ? 4 : 2;
            final w = (c.maxWidth - (cols - 1) * 12) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (icon, color, value, label, target) in stats)
                  SizedBox(
                    width: w,
                    child: InkWell(
                      onTap: () => go(target),
                      borderRadius: BorderRadius.circular(12),
                      child: Ink(
                        padding: const EdgeInsets.all(14),
                        decoration: spInkCard(shadow: spHardShadow(context, 3)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SpIconBadge(icon: icon, color: color, size: 36),
                            const SizedBox(height: 10),
                            Text(
                              value,
                              style: SpTypography.headlineMd.copyWith(
                                color: SpPal.ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              label,
                              style: SpTypography.labelMd.copyWith(
                                color: SpPal.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 26),
        SpSectionTitle(
          title: l10n.adminNeedsAttention,
          icon: Icons.priority_high,
        ),
        const SizedBox(height: 10),
        SpEmbroideredPanel(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              for (final p in low)
                _AttentionRow(
                  icon: Icons.inventory_2_outlined,
                  color: SpPal.red,
                  text: l10n.adminLowStockItem(p.name, p.stock),
                  onTap: () => go(AdminSection.products),
                ),
              for (final e in pending)
                _AttentionRow(
                  icon: Icons.how_to_reg_outlined,
                  color: SpPal.amber,
                  text: '${e.name.of(context)} · ${l10n.adminPending}',
                  onTap: () => go(AdminSection.experts),
                ),
              if (unread > 0)
                _AttentionRow(
                  icon: Icons.mark_chat_unread_outlined,
                  color: SpPal.green,
                  text: '${l10n.adminMessages}: $unread',
                  onTap: () => go(AdminSection.messages),
                ),
              if (open > 0)
                _AttentionRow(
                  icon: Icons.receipt_long_outlined,
                  color: SpPal.amber,
                  text: '${l10n.adminOpenOrders}: $open',
                  onTap: () => go(AdminSection.orders),
                ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        SpSectionTitle(
          title: l10n.adminRecentOrders,
          icon: Icons.history,
          trailing: TextButton(
            onPressed: () => go(AdminSection.orders),
            child: Text(
              l10n.adminViewAll,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final o in orders.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AdminOrderCard(order: o),
          ),
      ],
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            SpIconBadge(icon: icon, color: color, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: SpPal.ink),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Products ─────────────────────────────

class _Products extends ConsumerStatefulWidget {
  const _Products();

  @override
  ConsumerState<_Products> createState() => _ProductsState();
}

class _ProductsState extends ConsumerState<_Products> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (_query.isEmpty || p.name.toLowerCase().contains(_query)) p,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
          decoration: InputDecoration(
            hintText: l10n.adminSearchProducts,
            prefixIcon: const Icon(Icons.search, color: SpPal.green),
            filled: true,
            fillColor: SpPal.card,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0x4D201B16)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: SpPal.green, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (final p in products)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: spInkCard(shadow: spHardShadow(context, 2)),
              child: Row(
                children: [
                  SpPhoto(asset: p.imageAsset, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          p.nursery,
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            SpInkChip(
                              label: p.priceLabel,
                              icon: Icons.sell_outlined,
                            ),
                            SpInkChip(
                              label: l10n.adminStockLabel(p.stock),
                              icon: Icons.inventory_2_outlined,
                              iconColor:
                                  p.stock <= 5 ? Colors.white : SpPal.green,
                              color: p.stock <= 5 ? SpPal.red : SpPal.stone,
                              textColor:
                                  p.stock <= 5 ? Colors.white : SpPal.ink,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.adminEditProduct,
                    onPressed: () => showProductEditor(context, ref, p),
                    icon: const Icon(Icons.edit_outlined, color: SpPal.green),
                  ),
                  IconButton(
                    tooltip: l10n.adminDeleteProduct,
                    onPressed: () => _confirmDelete(context, p),
                    icon: const Icon(Icons.delete_outline, color: SpPal.red),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, StoreProduct p) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SpEmbroideredPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.adminDeleteConfirm(p.name),
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SpInkButton(
                        label: l10n.cancel,
                        color: SpPal.card,
                        textColor: SpPal.ink,
                        expand: true,
                        onPressed: () => Navigator.pop(dialogContext, false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SpInkButton(
                        label: l10n.adminDeleteProduct,
                        color: SpPal.red,
                        expand: true,
                        onPressed: () => Navigator.pop(dialogContext, true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true) {
      ref.read(storeControllerProvider.notifier).removeProduct(p.id);
      if (context.mounted) spSnack(context, l10n.adminDeleted);
    }
  }
}

/// Add (when [product] is null) or edit a product.
Future<void> showProductEditor(
  BuildContext context,
  WidgetRef ref,
  StoreProduct? product,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name = TextEditingController(text: product?.name ?? '');
  final nursery = TextEditingController(text: product?.nursery ?? '');
  final price = TextEditingController(
    text: product == null ? '' : product.price.toStringAsFixed(2),
  );
  final stock = TextEditingController(text: '${product?.stock ?? 10}');
  final descEn = TextEditingController(text: product?.description.en ?? '');
  final descAr = TextEditingController(text: product?.description.ar ?? '');

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SpEmbroideredPanel(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product == null
                      ? l10n.adminAddProduct
                      : l10n.adminEditProduct,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                SpInkField(
                  controller: name,
                  label: l10n.adminProductName,
                  icon: Icons.local_florist_outlined,
                  autofocus: product == null,
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: nursery,
                  label: l10n.adminProductNursery,
                  icon: Icons.storefront_outlined,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SpInkField(
                        controller: price,
                        label: l10n.adminProductPrice,
                        icon: Icons.sell_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SpInkField(
                        controller: stock,
                        label: l10n.adminProductStock,
                        icon: Icons.inventory_2_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: descAr,
                  label: l10n.adminProductDescAr,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: descEn,
                  label: l10n.adminProductDescEn,
                  maxLines: 3,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SpInkButton(
                        label: l10n.cancel,
                        color: SpPal.card,
                        textColor: SpPal.ink,
                        expand: true,
                        onPressed: () => Navigator.pop(dialogContext, false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SpInkButton(
                        key: const Key('product-editor-save'),
                        label: l10n.adminSave,
                        expand: true,
                        onPressed: () {
                          final ok = name.text.trim().isNotEmpty &&
                              double.tryParse(price.text.trim()) != null &&
                              int.tryParse(stock.text.trim()) != null;
                          if (!ok) {
                            spSnack(dialogContext, l10n.adminInvalidProduct);
                            return;
                          }
                          Navigator.pop(dialogContext, true);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  if (saved == true) {
    final store = ref.read(storeControllerProvider.notifier);
    final p = double.parse(price.text.trim());
    final s = int.parse(stock.text.trim());
    if (product == null) {
      store.addProduct(
        name: name.text.trim(),
        nursery: nursery.text.trim(),
        price: p,
        stock: s,
        descriptionEn: descEn.text.trim(),
        descriptionAr: descAr.text.trim(),
      );
    } else {
      store.updateProduct(
        product.id,
        (x) => x.copyWith(
          name: name.text.trim(),
          nursery: nursery.text.trim(),
          price: p,
          stock: s,
          description: x.description.copyWith(
            en: descEn.text.trim(),
            ar: descAr.text.trim(),
          ),
        ),
      );
    }
    if (context.mounted) spSnack(context, l10n.adminSaved);
  }
  for (final c in [name, nursery, price, stock, descEn, descAr]) {
    c.dispose();
  }
}

// ───────────────────────────── Orders ─────────────────────────────

class _Orders extends ConsumerStatefulWidget {
  const _Orders();

  @override
  ConsumerState<_Orders> createState() => _OrdersState();
}

class _OrdersState extends ConsumerState<_Orders> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final orders = [
      for (final o in ref.watch(ordersProvider))
        if (_filter == null || o.status == _filter) o,
    ];

    Widget chip(String label, OrderStatus? value) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: InkWell(
            onTap: () => setState(() => _filter = value),
            borderRadius: BorderRadius.circular(8),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: spInkCard(
                color: _filter == value ? SpPal.green : SpPal.card,
                radius: 8,
                width: 1.2,
              ),
              child: Text(
                label,
                style: SpTypography.labelMd.copyWith(
                  color: _filter == value ? Colors.white : SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip(l10n.adminFilterAll, null),
              for (final s in OrderStatus.values)
                chip(orderStatusLabel(l10n, s), s),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final o in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AdminOrderCard(order: o),
          ),
      ],
    );
  }
}

class _AdminOrderCard extends ConsumerWidget {
  const _AdminOrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final date = MaterialLocalizations.of(context).formatMediumDate(
      order.createdAt,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(shadow: spHardShadow(context, 2)),
      child: Row(
        children: [
          SpPhoto(asset: order.items.first.imageAsset, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ltr(order.id)} · ${order.customerName}',
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$date · ${l10n.orderItemsCount(order.itemCount)} · '
                  '${formatPrice(order.total)}',
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
                Text(
                  '${order.address.city} · ${ltr(order.address.phone)}',
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: CourierAssignButton(order: order),
          ),
          PopupMenuButton<OrderStatus>(
            tooltip: l10n.adminSetStatus,
            color: SpPal.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color(0x4D201B16)),
            ),
            onSelected: (s) {
              ref.read(ordersProvider.notifier).setStatus(order.id, s);
              spSnack(
                context,
                l10n.adminStatusChanged(order.id, orderStatusLabel(l10n, s)),
              );
            },
            itemBuilder: (_) => [
              for (final s in OrderStatus.values)
                PopupMenuItem(
                  value: s,
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: orderStatusColor(s)),
                      const SizedBox(width: 8),
                      Text(orderStatusLabel(l10n, s)),
                    ],
                  ),
                ),
            ],
            child: SpInkChip(
              icon: Icons.circle,
              iconColor: orderStatusColor(order.status),
              label: '${orderStatusLabel(l10n, order.status)} ▾',
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Customers ─────────────────────────────

class _Customers extends ConsumerWidget {
  const _Customers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final customers = ref.watch(customersProvider);
    final orders = ref.watch(ordersProvider);

    return Column(
      children: [
        for (final c in customers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: spInkCard(
                color: c.isActive ? SpPal.card : SpPal.stone,
                shadow: spHardShadow(context, 2),
              ),
              child: Row(
                children: [
                  SpAvatarArch(
                    initials: c.name
                        .split(' ')
                        .take(2)
                        .map((p) => p.substring(0, 1))
                        .join(),
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${c.email} · ${c.city}',
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.adminCustomerOrders(
                            orders
                                .where((o) => o.customerName == c.name)
                                .length,
                          ),
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SpInkChip(
                    icon: Icons.circle,
                    iconColor: c.isActive ? SpPal.green : SpPal.red,
                    label: c.isActive ? l10n.adminActive : l10n.adminBlocked,
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () =>
                        ref.read(customersProvider.notifier).toggleActive(c.id),
                    child: Text(
                      c.isActive ? l10n.adminBlock : l10n.adminUnblock,
                      style: SpTypography.labelLg.copyWith(
                        color: c.isActive ? SpPal.red : SpPal.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── Experts ─────────────────────────────

class _Experts extends ConsumerWidget {
  const _Experts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final experts = ref.watch(expertsProvider);
    final controller = ref.read(expertsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
          child: Row(
            children: [
              const Icon(Icons.key_outlined, color: SpPal.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.adminLoginAs(kExpertDemoPassword),
                  style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final e in experts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: spInkCard(
                color: e.approved ? SpPal.card : const Color(0xFFFBF0DC),
                shadow: spHardShadow(context, 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SpAvatarArch(initials: e.initials(context), size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.name.of(context),
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.ink,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${specialtyLabel(l10n, e.specialty)} · '
                              '${e.city.of(context)}',
                              style: SpTypography.labelSm.copyWith(
                                color: SpPal.red,
                              ),
                            ),
                            Text(
                              e.email,
                              style: SpTypography.labelSm.copyWith(
                                color: SpPal.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SpInkChip(
                        icon: Icons.circle,
                        iconColor: e.approved ? SpPal.green : SpPal.amber,
                        label:
                            e.approved ? l10n.adminApproved : l10n.adminPending,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      AvailabilityDot(available: e.available),
                      SpInkButton(
                        key: Key('admin-approve-${e.id}'),
                        label: e.approved ? l10n.adminHide : l10n.adminApprove,
                        color: e.approved ? SpPal.card : SpPal.green,
                        textColor: e.approved ? SpPal.red : Colors.white,
                        onPressed: () =>
                            controller.setApproved(e.id, !e.approved),
                      ),
                      SpInkButton(
                        key: Key('admin-message-${e.id}'),
                        label: l10n.adminMessageExpert,
                        icon: Icons.chat_bubble_outline,
                        color: SpPal.card,
                        textColor: SpPal.green,
                        onPressed: () => openChatWith(context, ref, e),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── Messages ─────────────────────────────

class _Messages extends ConsumerWidget {
  const _Messages();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final threads = ref.watch(myThreadsProvider);

    if (threads.isEmpty) {
      return SpEmptyState(
        icon: Icons.forum_outlined,
        title: l10n.chatsEmptyTitle,
        body: '',
        action: SpInkButton(
          label: l10n.adminExperts,
          icon: Icons.engineering_outlined,
          onPressed: () =>
              ref.read(adminSectionProvider.notifier).go(AdminSection.experts),
        ),
      );
    }
    return ThreadList(threads: threads);
  }
}

// ───────────────────────────── Settings ─────────────────────────────

class _Settings extends ConsumerWidget {
  const _Settings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;

    Widget row(IconData icon, String title, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SpIconBadge(icon: icon, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                value,
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpEmbroideredPanel(
          child: Column(
            children: [
              for (final a in kAdmins)
                row(Icons.admin_panel_settings_outlined, a.name, a.email),
              row(Icons.local_shipping_outlined, l10n.adminStoreSettings,
                  l10n.adminFreeDelivery(formatPrice(kFreeDeliveryFrom))),
              row(Icons.payments_outlined, l10n.cartDelivery,
                  l10n.adminDeliveryFee(formatPrice(kDeliveryFee))),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.language, icon: Icons.language),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, (code, label)) in [
              ('ar', l10n.arabic),
              ('en', l10n.english),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: SpInkButton(
                  label: label,
                  expand: true,
                  color: lang == code ? SpPal.green : SpPal.card,
                  textColor: lang == code ? Colors.white : SpPal.ink,
                  onPressed: () =>
                      ref.read(localeProvider.notifier).changeLocale(code),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 22),
        SpInkButton(
          label: l10n.logout,
          icon: Icons.logout,
          color: SpPal.red,
          expand: true,
          onPressed: () => _logout(context, ref),
        ),
      ],
    );
  }
}
