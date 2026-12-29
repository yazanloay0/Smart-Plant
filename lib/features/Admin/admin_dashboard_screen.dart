import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/geo/places.dart';
import '../notifications/notifications_screen.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/locale_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/staff_shell.dart';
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
import 'admin_customers_section.dart';
import 'admin_delivery_sections.dart';
import 'admin_reviews_section.dart';
import '../store/application/reviews_controller.dart';
import 'application/admins.dart';
import 'application/admin_section_controller.dart';
import '../store/application/product_errors.dart';
import '../orders/application/order_errors.dart';
import '../../core/models/plant_care.dart';
import '../store/presentation/widgets/product_traits.dart';
import 'admin_offers_section.dart';
import '../vendors/company_offers.dart';
import '../vendors/vendor_sizes.dart';
import '../feedback/feedback.dart';
import '../../core/widgets/sp_motion.dart';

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

    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final current = ref.watch(adminSectionProvider);

    return StaffShell(
      roleLabel: ar ? 'إدارة' : 'Admin',
      userName: session.name,
      index: AdminSection.values.indexOf(current),
      onSelect: (i) =>
          ref.read(adminSectionProvider.notifier).go(AdminSection.values[i]),
      onLogout: () => _logout(context, ref),
      topActions: [notificationsTopAction(context, ref)],
      sections: [
        for (final s in AdminSection.values)
          StaffSection(
            icon: _sectionInfo(l10n, s).icon,
            label: _sectionInfo(l10n, s).label,
            keyName: s.name,
            badge: _badgeFor(ref, s),
            action: switch (s) {
              AdminSection.products => SpInkButton(
                  key: const Key('admin-add-product'),
                  label: l10n.adminAddProduct,
                  icon: Icons.add,
                  onPressed: () => showProductEditor(context, ref, null),
                ),
              AdminSection.offers => SpInkButton(
                  key: const Key('admin-add-offer'),
                  label: ar ? 'عرض جديد' : 'New offer',
                  icon: Icons.add,
                  onPressed: () => showOfferForm(context, ref),
                ),
              _ => null,
            },
            builder: (_) => switch (s) {
              AdminSection.dashboard => const _Dashboard(),
              AdminSection.products => const _Products(),
              AdminSection.orders => const _Orders(),
              AdminSection.delivery => const AdminDeliverySection(),
              AdminSection.companies => const AdminCompaniesSection(),
              AdminSection.customers => const AdminCustomersSection(),
              AdminSection.reviews => const AdminReviewsSection(),
              AdminSection.offers => const _OffersPage(),
              AdminSection.experts => const _Experts(),
              AdminSection.messages => const _Messages(),
              AdminSection.feedback => const AdminFeedbackSection(),
              AdminSection.settings => const _Settings(),
            },
          ),
      ],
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
      AdminSection.offers => (
          label: l10n.localeName == 'ar' ? 'العروض' : 'Offers',
          icon: Icons.local_offer_outlined
        ),
      AdminSection.reviews => (
          label: l10n.localeName == 'ar' ? 'التقييمات' : 'Reviews',
          icon: Icons.star_outline_rounded
        ),
      AdminSection.experts => (
          label: l10n.adminExperts,
          icon: Icons.engineering_outlined
        ),
      AdminSection.messages => (
          label: l10n.adminMessages,
          icon: Icons.forum_outlined
        ),
      AdminSection.feedback => (
          label: l10n.localeName == 'ar' ? 'الشكاوى والملاحظات' : 'Complaints',
          icon: Icons.support_agent_outlined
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
      AdminSection.feedback => ref.watch(openFeedbackCountProvider),
      AdminSection.offers => ref.watch(pendingCompanyOffersCountProvider),
      AdminSection.reviews =>
        ref.watch(reviewsProvider).where((r) => r.stars <= 2).length,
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
    final waitingFeedback = ref.watch(openFeedbackCountProvider);
    final waitingOffers = ref.watch(pendingCompanyOffersCountProvider);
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
              if (waitingFeedback > 0)
                _AttentionRow(
                  icon: Icons.support_agent_outlined,
                  color: SpPal.red,
                  text: l10n.localeName == 'ar'
                      ? 'شكاوى وملاحظات بانتظار الرد: $waitingFeedback'
                      : 'Complaints waiting for a reply: $waitingFeedback',
                  onTap: () => go(AdminSection.feedback),
                ),
              if (waitingOffers > 0)
                _AttentionRow(
                  icon: Icons.local_offer_outlined,
                  color: SpPal.amber,
                  text: l10n.localeName == 'ar'
                      ? 'عروض شركات بانتظار موافقتك: $waitingOffers'
                      : 'Company offers to approve: $waitingOffers',
                  onTap: () => go(AdminSection.offers),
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
                            ProductSizesButton(product: p),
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
      final e =
          await ref.read(storeControllerProvider.notifier).removeProduct(p.id);
      if (context.mounted) {
        spSnack(context,
            e == null ? l10n.adminDeleted : productErrorText(context, e));
      }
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
    text: product == null ? '' : product.listPrice.toStringAsFixed(2),
  );
  final stock = TextEditingController(text: '${product?.stock ?? 10}');
  final descEn = TextEditingController(text: product?.description.en ?? '');
  final descAr = TextEditingController(text: product?.description.ar ?? '');
  var categories =
      product?.categoryTags ?? <StoreCategory>{StoreCategory.indoor};
  var treats = product?.treats ?? <PlantProblem>{};
  var care = product?.care ??
      const ProductCare(
        light: PlantLight.indirect,
        waterEveryDays: 7,
        difficulty: PlantDifficulty.easy,
        petSafe: false,
      );

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialog) => Dialog(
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
                  ProductTraitsFields(
                    categories: categories,
                    care: care,
                    onCategories: (v) => setDialog(() => categories = v),
                    onCare: (v) => setDialog(() => care = v),
                    treats: treats,
                    onTreats: (v) => setDialog(() => treats = v),
                  ),
                  const SizedBox(height: 14),
                  // Sizes (or weights), each with its own price and stock.
                  Row(
                    children: [
                      if (product != null) ProductSizesButton(product: product),
                      if (product != null) const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          product == null
                              ? (Localizations.localeOf(dialogContext)
                                          .languageCode ==
                                      'ar'
                                  ? 'بعد حفظ المنتج يمكنك إضافة أحجام له، لكل حجم سعره ومخزونه.'
                                  : 'Save the product first, then add sizes, each with its own price and stock.')
                              : (Localizations.localeOf(dialogContext)
                                          .languageCode ==
                                      'ar'
                                  ? 'عند وجود أحجام، يكون السعر هو سعر الحجم الأرخص والمخزون هو مجموعها.'
                                  : 'With sizes, the price is the cheapest one and the stock all of them together.'),
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                      ),
                    ],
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
    ),
  );

  if (saved == true) {
    final store = ref.read(storeControllerProvider.notifier);
    final p = double.parse(price.text.trim());
    final s = int.parse(stock.text.trim());
    String? error;
    if (product == null) {
      error = await store.addProduct(
        name: name.text.trim(),
        nursery: nursery.text.trim(),
        price: p,
        stock: s,
        descriptionEn: descEn.text.trim(),
        descriptionAr: descAr.text.trim(),
        categories: categories,
        care: care,
        treats: treats,
      );
    } else {
      error = await store.updateProduct(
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
          categoryTags: categories,
          care: care,
          treats: treats,
        ),
      );
    }
    if (context.mounted) {
      spSnack(context,
          error == null ? l10n.adminSaved : productErrorText(context, error));
    }
  }
  // Dispose after the sheet's closing animation; its fields still listen.
  Future<void>.delayed(const Duration(milliseconds: 500), () {
    for (final c in [name, nursery, price, stock, descEn, descAr]) {
      c.dispose();
    }
  });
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

    final status = PopupMenuButton<OrderStatus>(
      tooltip: l10n.adminSetStatus,
      color: SpPal.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0x4D201B16)),
      ),
      onSelected: (s) async {
        final error =
            await ref.read(ordersProvider.notifier).setStatus(order.id, s);
        if (!context.mounted) return;
        spSnack(
          context,
          error != null
              ? orderErrorText(context, error)
              : l10n.adminStatusChanged(order.id, orderStatusLabel(l10n, s)),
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
    );

    final info = Row(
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
                '${cityIn(context, order.address.city)} · ${ltr(order.address.phone)}',
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
      ],
    );

    return SpPress(
        child: Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(shadow: spHardShadow(context, 2)),
      child: LayoutBuilder(
        // Phones: the courier and the status go under the order.
        builder: (context, c) => c.maxWidth < 560
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [CourierAssignButton(order: order), status],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 8),
                  CourierAssignButton(order: order),
                  const SizedBox(width: 8),
                  status,
                ],
              ),
      ),
    ));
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

class _OffersPage extends ConsumerWidget {
  const _OffersPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final waiting = ref.watch(pendingCompanyOffersCountProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: ar
              ? (waiting > 0
                  ? 'عروض الشركات · $waiting بانتظار موافقتك'
                  : 'عروض الشركات')
              : (waiting > 0
                  ? 'Company offers · $waiting to approve'
                  : 'Company offers'),
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 4),
        Text(
          ar
              ? 'خصومات طلبتها الشركات على منتجاتها. عند موافقتك يتغير السعر في المتجر تلقائياً خلال أيام العرض.'
              : 'Discounts companies asked for on their products. Once approved, the store price changes on those days by itself.',
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 12),
        const AdminCompanyOffers(),
        const SizedBox(height: 28),
        SpSectionTitle(
          title: ar ? 'عروض سمارت بلانت على السلة' : 'SmartPlanet cart offers',
          icon: Icons.local_offer_outlined,
        ),
        const SizedBox(height: 10),
        const AdminOffersSection(),
      ],
    );
  }
}
