import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../store/application/store_controller.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final store = ref.watch(storeControllerProvider);
    final controller = ref.read(storeControllerProvider.notifier);
    final items = store.wishlist;

    return SpSubPage(
      eyebrow: l10n.favoritesEyebrow,
      title: l10n.favoritesTitle,
      pattern: SpTatreezPattern.flower,
      children: [
        if (items.isEmpty)
          SpEmptyState(
            icon: Icons.favorite_border,
            title: l10n.favoritesEmptyTitle,
            body: l10n.favoritesEmptyBody,
            action: SpInkButton(
              label: l10n.cartBrowse,
              icon: Icons.storefront_outlined,
              onPressed: () => spPopOrHome(context),
            ),
          )
        else
          for (final p in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () =>
                    spLeavePanel(context).push(AppRoutes.product(p.id)),
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  padding: const EdgeInsets.all(12),
                  decoration: spInkCard(shadow: spHardShadow(context, 3)),
                  child: Row(
                    children: [
                      SpPhoto(asset: p.imageAsset, size: 72),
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
                            Text(
                              p.priceLabel,
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.green,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.favoritesRemove,
                        onPressed: () => controller.toggleWishlist(p.id),
                        icon: const Icon(Icons.favorite, color: SpPal.red),
                      ),
                      IconButton.filled(
                        tooltip: l10n.productAddToCart,
                        style: IconButton.styleFrom(
                          backgroundColor: SpPal.green,
                          side: const BorderSide(color: Color(0x4D201B16)),
                        ),
                        onPressed: () {
                          controller.addToCart(p.id);
                          spSnack(context, l10n.productAdded(p.name));
                        },
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
