import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/application/orders_controller.dart';
import '../../../orders/orders_screen.dart';
import '../../../orders/orders_sheet.dart';
import '../../../shell/application/shell_tab_provider.dart';
import '../../../store/application/store_controller.dart';
import '../../../shell/quick_panels.dart';
import '../../../ai_assistant/ai_assistant.dart';
import '../../../experts/book_visit_sheet.dart';

// Home page sections that fill the page with things that change with the
// user's own data: their order on the way, shortcuts, the store by need and
// the season's offer.

bool _ar(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// The user's latest order that is still moving: where it is now. Hidden
/// when nothing is on its way.
class HomeActiveOrder extends ConsumerWidget {
  const HomeActiveOrder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = _ar(context);
    final active = [
      for (final o in ref.watch(myOrdersProvider))
        if (o.status == OrderStatus.processing ||
            o.status == OrderStatus.shipped)
          o,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (active.isEmpty) return const SizedBox.shrink();
    final o = active.first;
    final more = active.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: InkWell(
        key: const Key('home-active-order'),
        onTap: () => showMyOrders(context),
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: spInkCard(radius: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SpIconBadge(
                    icon: Icons.local_shipping_outlined,
                    color: Colors.white,
                    background: SpPal.green,
                    size: 38,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'طلبك الحالي' : 'Your order',
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.red,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${l10n.orderNumber(o.id)} · ${formatPrice(o.total)}',
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (more > 0)
                    SpInkChip(label: ar ? '+$more طلبات' : '+$more more'),
                  const Icon(Icons.chevron_right, color: SpPal.muted),
                ],
              ),
              const SizedBox(height: 12),
              OrderStatusTrack(status: o.status),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four shortcuts to what people come for most.
class HomeQuickActions extends ConsumerWidget {
  const HomeQuickActions({super.key, this.onOpenDoctor});

  final VoidCallback? onOpenDoctor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = _ar(context);
    final tabs = ref.read(shellTabProvider.notifier);
    final active = ref.watch(activeOrderCountProvider);

    final actions = [
      (
        key: 'doctor',
        icon: Icons.document_scanner_outlined,
        color: SpPal.red,
        label: ar ? 'شخّص نبتة' : 'Check a plant',
        badge: 0,
        onTap: onOpenDoctor ?? () => tabs.go(ShellTab.doctor),
      ),
      (
        key: 'garden',
        icon: Icons.eco_outlined,
        color: SpPal.green,
        label: ar ? 'حديقتي' : 'My garden',
        badge: 0,
        onTap: () => tabs.go(ShellTab.garden),
      ),
      (
        key: 'favorites',
        icon: Icons.favorite_border,
        color: SpPal.indigo,
        label: ar ? 'المفضلة' : 'Favorites',
        badge: 0,
        onTap: () => showFavorites(context),
      ),
      (
        key: 'orders',
        icon: Icons.receipt_long_outlined,
        color: SpPal.amber,
        label: ar ? 'طلباتي' : 'My orders',
        badge: active,
        onTap: () => showMyOrders(context),
      ),
    ];

    // Phones: eight round shortcuts in a grid, like app icons.
    if (MediaQuery.sizeOf(context).width < 700) {
      final favorites = ref.watch(storeControllerProvider).wishlistedIds.length;
      final more = [
        (
          key: 'visit',
          icon: Icons.engineering_outlined,
          color: const Color(0xFF2E6B8A),
          label: ar ? 'احجز مهندساً' : 'Book a visit',
          badge: 0,
          onTap: () => showBookVisit(context, ref),
        ),
        (
          key: 'store',
          icon: Icons.storefront_outlined,
          color: SpPal.green,
          label: ar ? 'المتجر' : 'Store',
          badge: 0,
          onTap: () => tabs.go(ShellTab.store),
        ),
        (
          key: 'offers',
          icon: Icons.local_offer_outlined,
          color: SpPal.red,
          label: ar ? 'العروض' : 'Offers',
          badge: 0,
          onTap: () => showOffers(context),
        ),
        (
          key: 'assistant',
          icon: Icons.auto_awesome_outlined,
          color: SpPal.amber,
          label: ar ? 'المساعد' : 'Assistant',
          badge: 0,
          onTap: () => showAiAssistant(context),
        ),
      ];
      final all = [
        for (final a in actions)
          a.key == 'favorites'
              ? (
                  key: a.key,
                  icon: a.icon,
                  color: a.color,
                  label: a.label,
                  badge: favorites,
                  onTap: a.onTap,
                )
              : a,
        ...more,
      ];
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
        child: GridView.count(
          crossAxisCount: 4,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 4,
          childAspectRatio: 1.08,
          children: [
            for (final a in all)
              InkWell(
                key: Key('home-quick-${a.key}'),
                onTap: a.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Badge(
                      isLabelVisible: a.badge > 0,
                      label: Text('${a.badge}'),
                      backgroundColor: SpPal.red,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: a.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(a.icon, color: a.color, size: 25),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      a.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: SpTypography.labelSm.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                key: Key('home-quick-${a.key}'),
                onTap: a.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: spInkCard(radius: 14),
                  child: Column(
                    children: [
                      Badge(
                        isLabelVisible: a.badge > 0,
                        label: Text('${a.badge}'),
                        backgroundColor: SpPal.red,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: a.color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(a.icon, color: a.color, size: 22),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          a.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
