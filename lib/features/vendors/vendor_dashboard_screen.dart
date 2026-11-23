import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/orders_controller.dart';
import '../orders/orders_screen.dart';
import '../store/application/store_controller.dart';
import 'application/vendors_controller.dart';
import 'vendor_product_form.dart';

/// Portal for companies that sell through SmartPlanet: their products
/// (live or waiting for approval), stock, sales and orders.
class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    ref.watch(companiesProvider);
    final company = ref.read(companiesProvider.notifier).byId(session.vendorId);

    if (company == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }

    final products = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.nursery == company.name) p,
    ];
    final ids = {for (final p in products) p.id};
    final orders = [
      for (final o in ref.watch(ordersProvider))
        if (o.status != OrderStatus.cancelled &&
            o.items.any((i) => ids.contains(i.productId)))
          o,
    ];
    var sold = 0;
    var sales = 0.0;
    for (final o in orders) {
      for (final i in o.items) {
        if (ids.contains(i.productId)) {
          sold += i.quantity;
          sales += i.total;
        }
      }
    }
    final low = products.where((p) => p.stock <= 5).length;

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SpTatreezBand.subtle(
                        cell: 2.5,
                        pattern: SpTatreezPattern.diamond,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          const SpBrandMark(height: 34),
                          const Spacer(),
                          const SpLanguageButton(),
                          IconButton(
                            key: const Key('vendor-logout'),
                            tooltip: l10n.logout,
                            onPressed: () {
                              ref.read(sessionProvider.notifier).signOut();
                              context.go(AppRoutes.welcome);
                            },
                            icon: const Icon(Icons.logout, color: SpPal.red),
                          ),
                        ],
                      ),
                    ),
                    SpPageHeading(
                      eyebrow: l10n.vendorTitle.toUpperCase(),
                      title: company.name,
                      subtitle: '${company.contactName} · ${company.city} · '
                          '${ltr(company.phone)}',
                      pattern: SpTatreezPattern.diamond,
                      trailing: company.approved
                          ? SpInkButton(
                              key: const Key('vendor-add-product'),
                              label: l10n.adminAddProduct,
                              icon: Icons.add,
                              onPressed: () =>
                                  showVendorProductForm(context, ref, company),
                            )
                          : null,
                    ),
                    const SizedBox(height: 18),
                    if (!company.approved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: spInkCard(
                            color: const Color(0xFFFBF0DC),
                            radius: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.hourglass_top,
                                  color: SpPal.amber),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.vendorPending,
                                  style: SpTypography.labelLg.copyWith(
                                    color: SpPal.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 640 ? 4 : 2;
                        final w = (c.maxWidth - (cols - 1) * 10) / cols;
                        final stats = [
                          (
                            Icons.local_florist_outlined,
                            SpPal.green,
                            '${products.length}',
                            l10n.vendorProducts
                          ),
                          (
                            Icons.shopping_bag_outlined,
                            SpPal.amber,
                            '$sold',
                            l10n.vendorSold
                          ),
                          (
                            Icons.payments_outlined,
                            SpPal.green,
                            formatPrice(sales),
                            l10n.vendorRevenue
                          ),
                          (
                            Icons.inventory_2_outlined,
                            SpPal.red,
                            '$low',
                            l10n.vendorLowStock
                          ),
                        ];
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final (icon, color, value, label) in stats)
                              SizedBox(
                                width: w,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: spInkCard(
                                    shadow: spHardShadow(context, 3),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SpIconBadge(
                                        icon: icon,
                                        color: color,
                                        size: 34,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        value,
                                        style: SpTypography.headlineMd.copyWith(
                                          color: SpPal.ink,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        label,
                                        style: SpTypography.labelSm.copyWith(
                                          color: SpPal.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.vendorProducts,
                      icon: Icons.local_florist_outlined,
                    ),
                    const SizedBox(height: 10),
                    if (products.isEmpty)
                      Text(
                        l10n.vendorNoProducts,
                        style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                      )
                    else
                      for (final p in products)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _VendorProductRow(product: p),
                        ),
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.statementTitle,
                      icon: Icons.account_balance_outlined,
                    ),
                    const SizedBox(height: 10),
                    _Statement(orders: orders, productIds: ids),
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.vendorOrders,
                      icon: Icons.receipt_long_outlined,
                    ),
                    const SizedBox(height: 10),
                    if (orders.isEmpty)
                      Text(
                        l10n.vendorNoOrders,
                        style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                      )
                    else
                      for (final o in orders)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: spInkCard(radius: 10, width: 1.2),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${ltr(o.id)} · ${o.address.city}',
                                        style: SpTypography.labelLg.copyWith(
                                          color: SpPal.ink,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        [
                                          for (final i in o.items)
                                            if (ids.contains(i.productId))
                                              '${i.name} ×${i.quantity}',
                                        ].join('، '),
                                        style: SpTypography.labelSm.copyWith(
                                          color: SpPal.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SpInkChip(
                                  icon: Icons.circle,
                                  iconColor: orderStatusColor(o.status),
                                  label: orderStatusLabel(l10n, o.status),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VendorProductRow extends ConsumerWidget {
  const _VendorProductRow({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = product;
    final store = ref.read(storeControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: spInkCard(
        color: p.approved ? SpPal.card : const Color(0xFFFBF0DC),
        shadow: spHardShadow(context, 2),
      ),
      child: Row(
        children: [
          SpPhoto(asset: p.imageAsset, size: 54),
          const SizedBox(width: 10),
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
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    SpInkChip(label: p.priceLabel, icon: Icons.sell_outlined),
                    SpInkChip(
                      icon: Icons.circle,
                      iconColor: p.approved ? SpPal.green : SpPal.amber,
                      label: p.approved ? l10n.vendorLive : l10n.vendorWaiting,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                l10n.adminProductStock,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
              const SizedBox(height: 4),
              SpQuantityStepper(
                value: p.stock,
                onChanged: (v) =>
                    store.updateProduct(p.id, (x) => x.copyWith(stock: v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Monthly statement: sales of this company's items in delivered orders,
/// SmartPlanet's commission and what the company receives.
class _Statement extends StatelessWidget {
  const _Statement({required this.orders, required this.productIds});

  final List<Order> orders;
  final Set<String> productIds;

  double _companyPart(Order o) => o.items
      .where((i) => productIds.contains(i.productId))
      .fold(0.0, (s, i) => s + i.total);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loc = MaterialLocalizations.of(context);

    // month key -> sales
    final months = <DateTime, double>{};
    var pending = 0.0;
    for (final o in orders) {
      final part = _companyPart(o);
      if (o.status == OrderStatus.delivered) {
        final at = o.deliveredAt ?? o.createdAt;
        final key = DateTime(at.year, at.month);
        months[key] = (months[key] ?? 0) + part;
      } else if (o.status != OrderStatus.cancelled) {
        pending += part;
      }
    }
    final keys = months.keys.toList()..sort((a, b) => b.compareTo(a));

    TextStyle head() => SpTypography.labelSm.copyWith(
          color: SpPal.muted,
          fontWeight: FontWeight.w700,
        );
    TextStyle cell([bool strong = false]) => SpTypography.labelLg.copyWith(
          color: SpPal.ink,
          fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
        );

    Widget row(String a, String b, String c, String d, TextStyle style) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text(a, style: style)),
              Expanded(flex: 2, child: Text(b, style: style)),
              Expanded(flex: 2, child: Text(c, style: style)),
              Expanded(flex: 2, child: Text(d, style: style)),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kSpLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(
            l10n.statementMonth,
            l10n.statementSales,
            l10n.statementCommission(
              (kCommissionRate * 100).round().toString(),
            ),
            l10n.statementNet,
            head(),
          ),
          Divider(height: 1, color: SpPal.ink.withValues(alpha: 0.4)),
          if (keys.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                l10n.statementEmpty,
                style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
              ),
            ),
          for (final k in keys)
            row(
              loc.formatMonthYear(k),
              formatPrice(months[k]!),
              formatPrice(months[k]! * kCommissionRate),
              formatPrice(months[k]! * (1 - kCommissionRate)),
              cell(),
            ),
          if (pending > 0) ...[
            Divider(height: 1, color: SpPal.ink.withValues(alpha: 0.2)),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.statementPending(formatPrice(pending)),
                style: SpTypography.labelMd.copyWith(color: SpPal.amber),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
