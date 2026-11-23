import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../ar/application/ar_model_registry.dart';
import '../../../notifications/application/notifications_controller.dart';
import '../../application/store_controller.dart';
import '../../../../core/widgets/sp_image.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen(
      {super.key, required this.onOpenAiDoctor, this.onOpenProfile});

  final VoidCallback onOpenAiDoctor;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final StoreState state = ref.watch(storeControllerProvider);
    final StoreController controller =
        ref.read(storeControllerProvider.notifier);
    final bool isWideLayout = MediaQuery.sizeOf(context).width >= 800;
    // Inside the shell, Scaffold(extendBody: true) exposes the bottom bar
    // height through MediaQuery padding; standalone it is the device inset.
    final double bottomPadding = MediaQuery.paddingOf(context).bottom;
    final double cartBarBottom =
        isWideLayout ? _kCartBarBottomWide : bottomPadding + _kCartBarGap;
    final double bottomClearance = isWideLayout
        ? _kBottomClearanceWide
        : bottomPadding + _kBottomClearance;

    return Container(
      color: _kPageBg,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottomClearance),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: SpTatreezBand.subtle(
                            cell: 2.5, pattern: SpTatreezPattern.diamond),
                      ),
                      _StoreHeader(
                        cartItemCount: state.cartItemCount,
                        onOpenProfile: onOpenProfile,
                      ),
                      _TitleBlock(onScan: onOpenAiDoctor),
                      _SearchBar(
                        query: state.searchQuery,
                        onChanged: controller.onSearchChanged,
                      ),
                      _CategoryChips(
                        selected: state.selectedCategory,
                        onSelect: controller.setCategory,
                      ),
                      const _FilterPills(),
                      const _PromoBanner(),
                      _FeaturedSection(
                        products: state.visibleProducts,
                        itemsCountLabel:
                            l10n.storeItemsCount(state.visibleProducts.length),
                        wishlistedIds: state.wishlistedIds,
                        onToggleWishlist: controller.toggleWishlist,
                        onAddToCart: controller.addToCart,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: cartBarBottom,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: _CartBar(
                    countLabel: l10n.storeCartCount(state.cartItemCount),
                    totalLabel: l10n.storeCartTotal(
                        '\$${state.cartTotal.toStringAsFixed(2)}'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const Color _kPageBg = SpPal.paper;
const Color _kInk = SpPal.ink;
const Color _kHairline = SpPal.ink;
const Color _kMuted = SpPal.muted;
const Color _kChipText = SpPal.ink;
const Color _kNursery = SpPal.red;
const Color _kBannerTextSoft = SpColors.onHeroMuted;
const Color _kBannerChipText = SpPal.stone;
const Color _kBannerCount = SpColors.onHeroMuted;
const Color _kStarAmber = SpPal.amber;

const double _kBottomClearance = 104;
const double _kCartBarGap = 12;
const double _kBottomClearanceWide = 120;
const double _kCartBarBottomWide = 20;

const String _kAvatarAsset = 'assets/images/avatar_elena.png';

String _categoryLabel(AppLocalizations l10n, StoreCategory c) => switch (c) {
      StoreCategory.allPlants => l10n.catAllPlants,
      StoreCategory.indoor => l10n.catIndoor,
      StoreCategory.lowLight => l10n.catLowLight,
      StoreCategory.petFriendly => l10n.catPetFriendly,
      StoreCategory.airPurifying => l10n.catAirPurifying,
      StoreCategory.succulents => l10n.catSucculents,
      StoreCategory.outdoor => l10n.catOutdoor,
      StoreCategory.ceramics => l10n.catCeramics,
    };

/// Sample badges come from the controller in English; map the known ones.
String _badgeLabel(AppLocalizations l10n, String raw) => switch (raw) {
      'Best Seller' => l10n.badgeBestSeller,
      'Low Light' => l10n.catLowLight,
      'Statement' => l10n.badgeStatement,
      'Air Purifying' => l10n.catAirPurifying,
      'Easy Care' => l10n.badgeEasyCare,
      'Low Water' => l10n.badgeLowWater,
      'Compact' => l10n.badgeCompact,
      'Organic' => l10n.badgeOrganic,
      'Artisan' => l10n.badgeArtisan,
      'Bright Light' => l10n.badgeBrightLight,
      'Pet Friendly' => l10n.badgePetFriendly,
      'Patio Ready' => l10n.badgePatioReady,
      _ => raw,
    };

void _showModuleStub(BuildContext context, String module) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpPal.ink,
        content: Text(
          AppLocalizations.of(context)!.storeModuleStub(module),
          style: SpTypography.bodyMd.copyWith(color: SpPal.card),
        ),
      ),
    );
}

class _StoreHeader extends ConsumerWidget {
  const _StoreHeader({required this.cartItemCount, this.onOpenProfile});

  final int cartItemCount;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    void stub(String module) => _showModuleStub(context, module);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Narrow phones drop the language button (it is also in Profile)
        // so the notifications bell always fits.
        final bool showLanguage = constraints.maxWidth >= 420;
        // On wide screens the shell sidebar already shows the brand, so the
        // header keeps only the "Store" title to avoid showing the logo twice.
        final bool showBrand = MediaQuery.sizeOf(context).width < 800;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: showBrand
                    // Phones: the approved logo (it already carries the name).
                    ? const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SpBrandMark(key: Key('store-brand'), height: 34),
                      )
                    // Wide screens: the sidebar has the logo, show the title.
                    : Text(
                        l10n.store,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 17,
                          color: SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              if (showLanguage) const SpLanguageButton(),
              IconButton(
                tooltip: l10n.storePhotoTo3d,
                icon: const Icon(
                  Icons.view_in_ar,
                  color: SpPal.green,
                ),
                onPressed: () => context.push(AppRoutes.create3d),
              ),
              _HeaderRoundButton(
                key: const Key('store-bell'),
                icon: Icons.notifications_outlined,
                semanticLabel: l10n.notifications,
                showDot: ref.watch(unreadNotificationCountProvider) > 0,
                onPressed: () => context.push(AppRoutes.notifications),
              ),
              _HeaderRoundButton(
                key: const Key('store-cart'),
                icon: Icons.shopping_bag_outlined,
                semanticLabel: l10n.shoppingCart,
                badgeLabel: '$cartItemCount',
                onPressed: () => context.push(AppRoutes.cart),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  key: const Key('store-avatar'),
                  onTap: onOpenProfile ?? () => stub(l10n.profile),
                  customBorder: const CircleBorder(),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: SpPal.green.withValues(alpha: 0.2),
                    child: ClipOval(
                      child: Image.asset(
                        _kAvatarAsset,
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: SpPal.stone,
                          child: Icon(
                            Icons.person,
                            size: 16,
                            color: SpPal.green,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderRoundButton extends StatelessWidget {
  const _HeaderRoundButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.showDot = false,
    this.badgeLabel,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool showDot;
  final String? badgeLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 22, color: SpPal.ink),
                if (showDot)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SpPal.green,
                        border: Border.all(color: _kPageBg, width: 1.5),
                      ),
                    ),
                  ),
                if (badgeLabel != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: SpPal.green,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeLabel!,
                        textAlign: TextAlign.center,
                        style: SpTypography.labelSm.copyWith(
                          color: SpColors.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.storeCuratedMarketplace,
                  style: SpTypography.labelSm.copyWith(
                    color: SpPal.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.storeFindYourPlant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.headlineLgMobile.copyWith(
                    color: _kInk,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const SizedBox(
                  width: 140,
                  child: SpTatreezBand.subtle(
                      cell: 2, pattern: SpTatreezPattern.diamond),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Tooltip(
            message: l10n.storeScanPlant,
            child: Material(
              color: SpPal.card,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const Key('store-scan'),
                onTap: onScan,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: spInkCard(
                    radius: 14,
                    width: 1.3,
                    shadow: spHardShadow(context, 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.center_focus_strong,
                        size: 18,
                        color: SpPal.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.storeScan,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.query, required this.onChanged});

  final String query;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(_SearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && widget.query != _controller.text) {
      _controller.value = TextEditingValue(text: widget.query);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool hasQuery = widget.query.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: SizedBox(
        height: 50,
        child: TextField(
          key: const Key('store-search-field'),
          onChanged: widget.onChanged,
          controller: _controller,
          textInputAction: TextInputAction.search,
          cursorColor: SpPal.green,
          style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
          decoration: InputDecoration(
            hintText: l10n.storeSearchHint,
            hintStyle: SpTypography.bodyMd.copyWith(color: _kMuted),
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 9, end: 8),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: SpPal.stone,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: kSpLine),
                ),
                child: const Icon(
                  Icons.search,
                  size: 18,
                  color: SpPal.green,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 49,
              minHeight: 46,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasQuery)
                    Material(
                      color: SpPal.card,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: const Key('store-clear-search'),
                        onTap: () {
                          _controller.clear();
                          widget.onChanged('');
                        },
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(
                            Icons.close,
                            size: 15,
                            color: SpPal.muted,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Material(
                    color: SpPal.green,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('store-tune'),
                      onTap: () =>
                          _showModuleStub(context, l10n.storeAdvancedFilters),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.tune,
                          size: 17,
                          color: SpColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            suffixIconConstraints: const BoxConstraints(
              minHeight: 44,
              minWidth: 40,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            filled: true,
            fillColor: SpPal.card,
            border: _searchBorder(),
            enabledBorder: _searchBorder(),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: SpPal.green,
                width: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _searchBorder() => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0x4D201B16)),
      );
}

const Map<StoreCategory, IconData> _kCategoryIcons = <StoreCategory, IconData>{
  StoreCategory.allPlants: Icons.yard,
  StoreCategory.lowLight: Icons.cloud_outlined,
  StoreCategory.petFriendly: Icons.pets,
  StoreCategory.airPurifying: Icons.air,
};

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelect});

  final StoreCategory selected;
  final ValueChanged<StoreCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: StoreCategory.values.length,
        itemBuilder: (BuildContext context, int index) {
          final StoreCategory category = StoreCategory.values[index];
          final bool isSelected = category == selected;
          final IconData? icon = _kCategoryIcons[category];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: Key('category-${category.name}'),
                onTap: () => onSelect(category),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? SpPal.green : SpPal.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kSpLine),
                    boxShadow: isSelected ? spHardShadow(context, 2) : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: 15,
                          color: isSelected ? SpColors.onPrimary : _kNursery,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        _categoryLabel(AppLocalizations.of(context)!, category),
                        style: SpTypography.labelMd.copyWith(
                          color: isSelected ? SpColors.onPrimary : _kChipText,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterPills extends StatelessWidget {
  const _FilterPills();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<(String, String)> pills = <(String, String)>[
      (l10n.storeSort, l10n.storePopularity),
      (l10n.storePrice, l10n.storeAll),
      (l10n.storeLight, l10n.storeAny),
      (l10n.storeDifficulty, l10n.storeEasy),
    ];
    return SizedBox(
      height: 34,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        itemCount: pills.length,
        itemBuilder: (BuildContext context, int index) {
          final (String label, String value) = pills[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: SpPal.card,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: Key('filter-pill-$index'),
                onTap: () =>
                    _showModuleStub(context, l10n.storeRefinedFiltering),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kSpLine),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$label: ',
                        style: SpTypography.labelSm.copyWith(color: _kChipText),
                      ),
                      Text(
                        value,
                        style: SpTypography.labelSm.copyWith(
                          color: _kInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.expand_more,
                        size: 14,
                        color: SpPal.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: spInkCard(
          color: SpPal.green,
          shadow: spHardShadow(context),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool showDiscount = constraints.maxWidth >= 480;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: SpPal.card.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_florist,
                              size: 12,
                              color: _kBannerChipText,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l10n.storeLimitedOffer,
                              style: SpTypography.labelSm.copyWith(
                                color: _kBannerChipText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        l10n.storeEndsSunday,
                        style: SpTypography.labelSm.copyWith(
                          color: _kBannerCount,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.storeSpringSale,
                              style: SpTypography.headlineMd.copyWith(
                                color: SpColors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              l10n.storeSpringSaleBody,
                              style: SpTypography.labelMd.copyWith(
                                color: _kBannerTextSoft,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showDiscount) ...[
                        const SizedBox(width: 24),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '10%',
                              style: SpTypography.displayLg.copyWith(
                                color: SpColors.onPrimary,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.storeOffPlanters,
                              style: SpTypography.labelSm.copyWith(
                                color: _kBannerTextSoft,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: SpPal.card,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('promo-shop'),
                      onTap: () => context.push(AppRoutes.offers),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.storeShopCurated,
                              style: SpTypography.labelMd.copyWith(
                                color: SpPal.green,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.arrow_forward,
                              size: 13,
                              color: SpPal.green,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({
    required this.products,
    required this.itemsCountLabel,
    required this.wishlistedIds,
    required this.onToggleWishlist,
    required this.onAddToCart,
  });

  final List<StoreProduct> products;
  final String itemsCountLabel;
  final Set<String> wishlistedIds;
  final ValueChanged<String> onToggleWishlist;
  final ValueChanged<String> onAddToCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final bool compactHeader = width < 500;
          final int columns = width >= 1000
              ? 4
              : width >= 720
                  ? 3
                  : 2;
          final double cardExtent = switch (columns) {
            4 => 336,
            3 => 322,
            _ => 288,
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.storeFeatured,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.headlineMd.copyWith(
                        color: _kInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    itemsCountLabel,
                    style: SpTypography.labelSm.copyWith(
                      color: SpPal.muted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tooltip(
                    message: l10n.storeGridView,
                    child: Material(
                      color: SpPal.card,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        key: const Key('filter-view'),
                        onTap: () =>
                            _showModuleStub(context, l10n.storeGridListView),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compactHeader ? 8 : 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kSpLine),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!compactHeader) ...[
                                Text(
                                  l10n.storeView,
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpPal.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              const Icon(
                                Icons.grid_view,
                                size: 14,
                                color: SpPal.green,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (products.isEmpty)
                const _EmptyState()
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: cardExtent,
                  ),
                  itemCount: products.length,
                  itemBuilder: (BuildContext context, int index) {
                    final StoreProduct product = products[index];
                    return _StoreProductCard(
                      product: product,
                      wishlisted: wishlistedIds.contains(product.id),
                      onToggleWishlist: () => onToggleWishlist(product.id),
                      onAddToCart: () => onAddToCart(product.id),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const Key('store-empty'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kHairline),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: SpPal.card,
            ),
            child: const Icon(
              Icons.yard_outlined,
              size: 26,
              color: SpPal.green,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.storeEmptyTitle,
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(
              color: _kInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.storeEmptyBody,
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        ],
      ),
    );
  }
}

class _StoreProductCard extends StatelessWidget {
  const _StoreProductCard({
    required this.product,
    required this.wishlisted,
    required this.onToggleWishlist,
    required this.onAddToCart,
  });

  final StoreProduct product;
  final bool wishlisted;
  final VoidCallback onToggleWishlist;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String? modelAsset =
        product.modelAsset ?? ArModelRegistry.assetFor(product.id);

    return InkWell(
      key: Key('store-product-${product.id}'),
      onTap: () => context.push(AppRoutes.product(product.id)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: spInkCard(shadow: spHardShadow(context, 3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  spImage(
                    product.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: SpPal.stone,
                      child: Icon(
                        Icons.yard,
                        size: 32,
                        color: SpPal.muted,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Row(
                      children: [
                        _BadgeChip(
                            label: _badgeLabel(l10n, product.badgeLabel)),
                        if (product.discountLabel != null) ...[
                          const SizedBox(width: 4),
                          _BadgeChip(
                            label: product.discountLabel!,
                            emphasized: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: SpPal.card,
                      shape: const CircleBorder(),
                      elevation: 0,
                      child: InkWell(
                        key: Key('wishlist-${product.id}'),
                        onTap: onToggleWishlist,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(
                            wishlisted
                                ? Icons.favorite
                                : Icons.favorite_outline,
                            size: 16,
                            color: wishlisted ? SpPal.red : SpPal.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (modelAsset != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Tooltip(
                        message: l10n.storeViewInSpace,
                        child: Material(
                          color: SpPal.card,
                          shape: const CircleBorder(),
                          elevation: 0,
                          child: InkWell(
                            key: Key('ar-${product.id}'),
                            onTap: () => context.push(
                              Uri(
                                path: AppRoutes.arPreview,
                                queryParameters: <String, String>{
                                  'model': modelAsset,
                                  'title': product.name,
                                  'image': product.imageAsset,
                                },
                              ).toString(),
                            ),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.view_in_ar_rounded,
                                size: 17,
                                color: SpPal.green,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nursery,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelSm.copyWith(
                      color: _kNursery,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: _kInk,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: _kStarAmber),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          '${product.rating} (${product.reviewCount})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (product.oldPriceLabel != null) ...[
                              Text(
                                product.oldPriceLabel!,
                                style: SpTypography.labelSm.copyWith(
                                  color: SpPal.muted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                product.priceLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SpTypography.labelLg.copyWith(
                                  color: _kInk,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: SpPal.green,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: Key('add-cart-${product.id}'),
                          onTap: onAddToCart,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(
                              Icons.add,
                              size: 18,
                              color: SpColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, this.emphasized = false});

  final String label;

  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: emphasized ? SpPal.green : SpPal.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: SpTypography.labelSm.copyWith(
          color: emphasized ? SpColors.onPrimary : _kInk,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({required this.countLabel, required this.totalLabel});

  final String countLabel;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const Key('store-cart-bar'),
      padding: const EdgeInsets.fromLTRB(12, 11, 11, 11),
      decoration: spInkCard(
        color: SpPal.green,
        radius: 14,
        shadow: spHardShadow(context, 3),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SpColors.onPrimary.withValues(alpha: 0.12),
              border: Border.all(
                color: SpColors.onPrimary.withValues(alpha: 0.10),
              ),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 21,
              color: SpColors.onPrimary,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  totalLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    color: SpColors.onPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  countLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelSm.copyWith(
                    color: _kBannerCount,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: SpPal.card,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const Key('view-cart'),
              onTap: () => context.push(AppRoutes.cart),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 14, 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.storeViewCart,
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: SpPal.green,
                    ),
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
