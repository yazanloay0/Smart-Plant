import '../../core/geo/places.dart';
import '../../core/format/counts.dart';
import '../feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'vendor_sizes.dart';
import '../notifications/notifications_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../shell/presentation/server_notice.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/staff_shell.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/orders_controller.dart';
import '../store/application/store_controller.dart';
import 'application/vendors_controller.dart';
import 'vendor_product_form.dart';
import 'vendor_reviews_section.dart';
import '../store/application/reviews_controller.dart';
import '../posts/posts.dart';
import 'company_profile_form.dart';
import '../experts/application/chat_controller.dart';
import '../store/presentation/widgets/product_questions.dart';
import 'company_offers.dart';
import '../experts/messages_panel.dart';
import 'vendor_orders.dart';
import '../../core/widgets/sp_auto_grid.dart';
import 'vendor_sales.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    ref.watch(companiesProvider);
    final companies = ref.read(companiesProvider.notifier);
    final company = companies.byId(session.vendorId ?? '') ??
        (session.role == SessionRole.vendor && session.email != null
            ? companies.byEmail(session.email!)
            : null);

    if (company == null) {
      // Their page needs the list from the server first.
      if (session.role == SessionRole.vendor &&
          !ref.read(companiesProvider.notifier).fromServer) {
        return const Scaffold(
          backgroundColor: SpPal.paper,
          body: Center(child: LoadingOrRetry()),
        );
      }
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
        if (ids.contains(i.productId) && !i.unavailable) {
          sold += i.quantity;
          sales += i.total;
        }
      }
    }
    final lowProducts = [
      for (final p in products)
        if (p.approved && p.stock <= kLowStock) p
    ]..sort((a, b) => a.stock.compareTo(b.stock));
    final low = lowProducts.length;
    final toPack = orders
        .where((o) => vendorStage(o, company.name) == VendorOrderStage.toPack)
        .length;
    final offers = ref.watch(myCompanyOffersProvider).valueOrNull ?? const [];
    final runningOffers = offers.where((o) => o.running).length;

    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final waitingReviews = ref
        .watch(reviewsProvider)
        .where((r) => ids.contains(r.productId) && r.reply == null)
        .length;
    final threads = ref.watch(myThreadsProvider);
    final openQuestions = ref.watch(openQuestionsCountProvider);
    final unreadChats = ref.watch(myUnreadChatsProvider);
    Widget muted(String t) => Text(
          t,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        );

    String? pageId;
    for (final p in products) {
      pageId ??= p.companyId;
    }

    return StaffShell(
      roleLabel: ar ? 'شركة' : 'Company',
      userName: company.name,
      subtitle: cityIn(context, company.city),
      photo: company.logo,
      maxContentWidth: 1800,
      topActions: [
        notificationsTopAction(context, ref),
        StaffTopAction(
          keyName: 'messages',
          icon: Icons.chat_bubble_outline,
          label: ar ? 'الرسائل' : 'Messages',
          badge: unreadChats,
          onTap: () => showMessagesPanel(context),
        ),
        StaffTopAction(
          keyName: 'orders',
          icon: Icons.inventory_2_outlined,
          label: ar ? 'بانتظار التجهيز' : 'To pack',
          badge: toPack,
          section: 'orders',
        ),
        StaffTopAction(
          keyName: 'questions',
          icon: Icons.help_outline,
          label: ar ? 'أسئلة العملاء' : 'Questions',
          badge: openQuestions,
          section: 'questions',
        ),
        StaffTopAction(
          keyName: 'reviews',
          icon: Icons.star_outline_rounded,
          label: ar ? 'تقييمات بانتظار الرد' : 'Reviews',
          badge: waitingReviews,
          section: 'reviews',
        ),
        StaffTopAction(
          keyName: 'offers',
          icon: Icons.local_offer_outlined,
          label: ar ? 'عرض جديد' : 'New offer',
          primary: true,
          section: 'offers',
        ),
        if (pageId != null)
          StaffTopAction(
            keyName: 'page',
            icon: Icons.storefront_outlined,
            label: ar
                ? 'صفحتنا كما يراها العميل'
                : 'Our page as customers see it',
            onTap: () => context.push(AppRoutes.company(pageId!)),
          ),
      ],
      onLogout: () {
        ref.read(sessionProvider.notifier).signOut();
        context.go(AppRoutes.welcome);
      },
      sections: [
        // ── Overview: numbers and the money ──
        StaffSection(
          icon: Icons.space_dashboard_outlined,
          label: ar ? 'الرئيسية' : 'Overview',
          keyName: 'overview',
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!company.approved)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: spInkCard(
                    color: const Color(0xFFFBF0DC),
                    radius: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.hourglass_top, color: SpPal.amber),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.vendorPending,
                          style:
                              SpTypography.labelLg.copyWith(color: SpPal.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              StaffStatGrid(
                children: [
                  StaffStat(
                    icon: Icons.local_florist_outlined,
                    color: SpPal.green,
                    value: '${products.length}',
                    label: l10n.vendorProducts,
                  ),
                  StaffStat(
                    icon: Icons.shopping_bag_outlined,
                    color: SpPal.amber,
                    value: '$sold',
                    label: l10n.vendorSold,
                  ),
                  StaffStat(
                    icon: Icons.payments_outlined,
                    color: SpPal.green,
                    value: formatPrice(sales),
                    label: l10n.vendorRevenue,
                  ),
                  StaffStat(
                    icon: Icons.inventory_2_outlined,
                    color: SpPal.red,
                    value: '$low',
                    label: l10n.vendorLowStock,
                  ),
                ],
              ),
              if (toPack > 0) ...[
                const SizedBox(height: 16),
                _Alert(
                  key: const Key('vendor-alert-pack'),
                  icon: Icons.inventory_2_outlined,
                  color: SpPal.amber,
                  text: ar
                      ? 'بانتظار التجهيز: ${arOrders(toPack)}. بعد التجهيز اضغطوا «جاهز للاستلام».'
                      : '${enCount(toPack, 'order')} to pack. Pack and mark as ready.',
                  action: ar ? 'للطلبات' : 'Orders',
                  section: 'orders',
                ),
              ],
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final chart = StaffPanel(
                    title: ar ? 'المبيعات' : 'Sales',
                    icon: Icons.bar_chart_rounded,
                    child: VendorSalesChart(orders: orders, productIds: ids),
                  );
                  final top = StaffPanel(
                    title: ar ? 'الأكثر مبيعاً' : 'Best sellers',
                    icon: Icons.emoji_events_outlined,
                    child:
                        VendorTopProducts(orders: orders, products: products),
                  );
                  if (c.maxWidth < 1000) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [chart, const SizedBox(height: 16), top],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: top),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final statement = StaffPanel(
                    title: l10n.statementTitle,
                    icon: Icons.account_balance_outlined,
                    child: _Statement(orders: orders, productIds: ids),
                  );
                  if (lowProducts.isEmpty) return statement;
                  final lowPanel = StaffPanel(
                    title: ar ? 'أوشك على النفاد' : 'Running low',
                    icon: Icons.warning_amber_rounded,
                    child: Column(
                      children: [
                        for (final p in lowProducts.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _VendorProductRow(product: p, compact: true),
                          ),
                      ],
                    ),
                  );
                  if (c.maxWidth < 1000) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        lowPanel,
                        const SizedBox(height: 16),
                        statement
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: statement),
                      const SizedBox(width: 16),
                      Expanded(child: lowPanel),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        // ── Products ──
        StaffSection(
          icon: Icons.local_florist_outlined,
          label: l10n.vendorProducts,
          keyName: 'products',
          badge: low,
          action: company.approved
              ? SpInkButton(
                  key: const Key('vendor-add-product'),
                  label: l10n.adminAddProduct,
                  icon: Icons.add,
                  onPressed: () => showVendorProductForm(context, ref, company),
                )
              : null,
          builder: (context) => products.isEmpty
              ? muted(l10n.vendorNoProducts)
              : SpAutoGrid(
                  minTile: 460,
                  children: [
                    for (final p in products) _VendorProductRow(product: p),
                  ],
                ),
        ),
        // ── Orders with our products ──
        StaffSection(
          icon: Icons.receipt_long_outlined,
          label: l10n.vendorOrders,
          keyName: 'orders',
          badge: toPack,
          builder: (context) => orders.isEmpty
              ? muted(l10n.vendorNoOrders)
              : VendorOrdersSection(
                  orders: orders,
                  productIds: ids,
                  company: company.name,
                ),
        ),
        // ── Offers on our products (the admin approves) ──
        StaffSection(
          icon: Icons.local_offer_outlined,
          label: ar ? 'العروض والخصومات' : 'Offers',
          keyName: 'offers',
          badge: runningOffers,
          builder: (context) => VendorOffersSection(products: products),
        ),
        // ── Reviews and replies ──
        StaffSection(
          icon: Icons.star_outline_rounded,
          label: ar ? 'التقييمات' : 'Reviews',
          keyName: 'reviews',
          badge: waitingReviews,
          builder: (context) => VendorReviewsSection(
            company: company.name,
            products: products,
          ),
        ),
        // ── Questions customers asked on our products ──
        StaffSection(
          icon: Icons.help_outline,
          label: ar ? 'أسئلة العملاء' : 'Customer questions',
          keyName: 'questions',
          badge: openQuestions,
          builder: (context) => const QuestionsInbox(),
        ),
        // ── Messages from customers ──
        StaffSection(
          icon: Icons.forum_outlined,
          label: ar ? 'الرسائل' : 'Messages',
          keyName: 'messages',
          badge: unreadChats,
          builder: (context) => InboxTwoPane(
            threads: threads,
            empty: muted(ar
                ? 'عندما يراسلكم عميل من صفحة الشركة، تظهر المحادثة هنا.'
                : 'When a customer messages you from your page, it shows here.'),
          ),
        ),
        // ── Posts customers see ──
        StaffSection(
          icon: Icons.campaign_outlined,
          label: ar ? 'منشوراتي' : 'My posts',
          keyName: 'posts',
          builder: (context) => const MyPostsSection(),
        ),
        // ── The company's public page ──
        StaffSection(
          icon: Icons.storefront_outlined,
          label: ar ? 'ملف الشركة' : 'Company profile',
          keyName: 'profile',
          builder: (context) => const CompanyProfileForm(),
        ),
        StaffSection(
          icon: Icons.support_agent_outlined,
          label: ar ? 'الشكاوى والملاحظات' : 'Complaints & feedback',
          keyName: 'feedback',
          builder: (context) => const FeedbackPanel(),
        ),
      ],
    );
  }
}

/// At or under this many units, a product is "running low".
const int kLowStock = 5;

/// A coloured line on the overview with a button to the section it is about.
class _Alert extends StatelessWidget {
  const _Alert({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
    required this.action,
    required this.section,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String action;

  /// keyName of the section the button opens.
  final String section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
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
          TextButton(
            onPressed: () => StaffShell.goTo(context, section),
            child: Text(
              action,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.green,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorProductRow extends ConsumerWidget {
  const _VendorProductRow({required this.product, this.compact = false});

  final StoreProduct product;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final p = product;
    final store = ref.read(storeControllerProvider.notifier);
    final out = p.stock == 0;
    final low = !out && p.stock <= kLowStock;

    Widget stockChip() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: (out ? SpPal.red : SpPal.amber).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            out
                ? (ar ? 'نفد من المخزون' : 'Out of stock')
                : (ar ? 'أوشك على النفاد' : 'Running low'),
            style: SpTypography.labelSm.copyWith(
              color: out ? SpPal.red : const Color(0xFF8A5A00),
              fontWeight: FontWeight.w900,
            ),
          ),
        );

    return Container(
      key: Key('vendor-product-${p.id}'),
      padding: const EdgeInsets.all(10),
      decoration: spInkCard(
        color: !p.approved
            ? const Color(0xFFFBF0DC)
            : out
                ? const Color(0xFFFBE9E7)
                : SpPal.card,
        shadow: compact ? null : spHardShadow(context, 2),
      ),
      child: Row(
        children: [
          SpPhoto(asset: p.imageAsset, size: compact ? 44 : 54),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (!compact)
                      SpInkChip(
                        label: p.salePercent == null
                            ? p.priceLabel
                            : '${p.priceLabel} (-${p.salePercent}%)',
                        icon: p.salePercent == null
                            ? Icons.sell_outlined
                            : Icons.local_offer,
                      ),
                    if (!compact)
                      SpInkChip(
                        icon: Icons.circle,
                        iconColor: p.approved ? SpPal.green : SpPal.amber,
                        label:
                            p.approved ? l10n.vendorLive : l10n.vendorWaiting,
                      ),
                    if (out || low) stockChip(),
                    if (!compact) ProductSizesButton(product: p),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.adminProductStock,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
              const SizedBox(height: 4),
              // With sizes, stock is kept per size (in the sizes window).
              if (p.hasVariants)
                Text(
                  '${p.stock}',
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SpQuantityStepper(
                      value: p.stock,
                      onChanged: (v) => store.updateProduct(
                          p.id, (x) => x.copyWith(stock: v)),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: ar ? 'إضافة 10' : 'Add 10',
                      child: InkWell(
                        key: Key('vendor-restock-${p.id}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () async {
                          final error = await store.updateProduct(
                              p.id, (x) => x.copyWith(stock: x.stock + 10));
                          if (context.mounted) {
                            spSnack(
                              context,
                              error == null
                                  ? (ar
                                      ? 'أصبح المخزون ${p.stock + 10}'
                                      : 'Stock is now ${p.stock + 10}')
                                  : (ar ? 'تعذّر الحفظ' : 'Could not save'),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 7),
                          decoration: BoxDecoration(
                            color: SpPal.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ltr('+10'),
                            style: SpTypography.labelMd.copyWith(
                              color: SpPal.green,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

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
