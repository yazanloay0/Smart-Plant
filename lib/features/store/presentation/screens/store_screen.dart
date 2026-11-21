import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../ar/application/ar_model_registry.dart';
import '../../application/store_controller.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen(
      {super.key, required this.onOpenAiDoctor, this.onOpenProfile});

  final VoidCallback onOpenAiDoctor;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                        itemsCountLabel: state.itemsCountLabel,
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
                    countLabel: state.cartCountLabel,
                    totalLabel: state.cartTotalLabel,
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

const Color _kPageBg = SpColors.surface;
const Color _kInk = SpColors.onSurface;
const Color _kHairline = SpColors.hairline;
const Color _kMuted = SpColors.outline;
const Color _kChipText = SpColors.onSurfaceVariant;
const Color _kNursery = SpColors.primaryContainer;
const Color _kBannerTextSoft = SpColors.onHeroMuted;
const Color _kBannerChipText = SpColors.primaryFixed;
const Color _kBannerCount = SpColors.onHeroMuted;
const Color _kStarAmber = SpColors.warning;

const double _kBottomClearance = 104;
const double _kCartBarGap = 12;
const double _kBottomClearanceWide = 120;
const double _kCartBarBottomWide = 20;

const String _kAvatarAsset = 'assets/images/avatar_elena.png';

void _showModuleStub(BuildContext context, String module) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpColors.onSurface,
        content: Text(
          '$module ships with its own feature module.',
          style: SpTypography.bodyMd
              .copyWith(color: SpColors.surfaceContainerLowest),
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
        final bool showBell = constraints.maxWidth >= 420;
        // On wide screens the shell sidebar already shows the brand, so the
        // header keeps only the "Store" title to avoid showing the logo twice.
        final bool showBrand = MediaQuery.sizeOf(context).width < 800;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              if (showBrand) ...[
                const SpBrandMark(key: Key('store-brand')),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: !showBrand
                    ? Text(
                        l10n.store,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 17,
                          color: SpColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.titleMd.copyWith(
                              fontSize: 17,
                              color: SpColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.storefront,
                                size: 12,
                                color: SpColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.store,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              const SpLanguageButton(),
              IconButton(
                tooltip: 'Photo to 3D',
                icon: const Icon(
                  Icons.auto_awesome_rounded,
                  color: SpColors.primary,
                ),
                onPressed: () => context.push(AppRoutes.create3d),
              ),
              if (showBell)
                _HeaderRoundButton(
                  key: const Key('store-bell'),
                  icon: Icons.notifications_outlined,
                  semanticLabel: l10n.notifications,
                  showDot: true,
                  onPressed: () => stub(l10n.notifications),
                ),
              _HeaderRoundButton(
                key: const Key('store-cart'),
                icon: Icons.shopping_bag_outlined,
                semanticLabel: l10n.shoppingCart,
                badgeLabel: '$cartItemCount',
                onPressed: () => stub('Cart & checkout'),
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
                    backgroundColor: SpColors.primary.withValues(alpha: 0.2),
                    child: ClipOval(
                      child: Image.asset(
                        _kAvatarAsset,
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: SpColors.surfaceContainerHigh,
                          child: Icon(
                            Icons.person,
                            size: 16,
                            color: SpColors.primary,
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
                Icon(icon, size: 22, color: SpColors.onSurface),
                if (showDot)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SpColors.primary,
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
                        color: SpColors.primaryContainer,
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
                  'CURATED MARKETPLACE',
                  style: SpTypography.labelSm.copyWith(
                    color: SpColors.primaryContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Find Your Plant',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.headlineMd.copyWith(
                    color: _kInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Tooltip(
            message: 'Scan a plant',
            child: Material(
              color: SpColors.surfaceContainerLowest,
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
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _kHairline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.center_focus_strong,
                        size: 18,
                        color: SpColors.primaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Scan',
                        style: SpTypography.labelMd.copyWith(
                          color: SpColors.primary,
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
          cursorColor: SpColors.primary,
          style: SpTypography.bodyMd.copyWith(color: SpColors.onSurface),
          decoration: InputDecoration(
            hintText: 'Search plants, pots and care tools',
            hintStyle: SpTypography.bodyMd.copyWith(color: _kMuted),
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 9, end: 8),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: SpColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.search,
                  size: 18,
                  color: SpColors.primaryContainer,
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
                      color: SpColors.surfaceContainerLow,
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
                            color: SpColors.outline,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Material(
                    color: SpColors.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('store-tune'),
                      onTap: () => _showModuleStub(context, 'Advanced filters'),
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
            fillColor: SpColors.surfaceContainerLowest,
            border: _searchBorder(),
            enabledBorder: _searchBorder(),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: SpColors.primary,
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
        borderSide: const BorderSide(color: SpColors.hairline),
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
                    color: isSelected
                        ? SpColors.primary
                        : SpColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? SpColors.primary : SpColors.hairline,
                    ),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: SpColors.softShadow,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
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
                        category.label,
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

  static const List<(String, String)> _pills = <(String, String)>[
    ('Sort', 'Popularity'),
    ('Price', 'All'),
    ('Light', 'Any'),
    ('Difficulty', 'Easy'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        itemCount: _pills.length,
        itemBuilder: (BuildContext context, int index) {
          final (String label, String value) = _pills[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: SpColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: Key('filter-pill-$index'),
                onTap: () => _showModuleStub(context, 'Refined filtering'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: SpColors.hairline),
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
                        color: SpColors.outline,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [SpColors.heroStart, SpColors.heroEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: SpColors.softShadow,
              blurRadius: 24,
              offset: Offset(0, 10),
              spreadRadius: -8,
            ),
          ],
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
                          color: SpColors.surfaceContainerLowest.withValues(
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
                              'Limited Offer',
                              style: SpTypography.labelSm.copyWith(
                                color: _kBannerChipText,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Ends Sunday',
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
                              'Spring Botanical Sale',
                              style: SpTypography.headlineMd.copyWith(
                                color: SpColors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Up to 25% off beginner air purifiers with a '
                              'hand-crafted ceramic planter included.',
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
                              '25%',
                              style: SpTypography.displayLg.copyWith(
                                color: SpColors.onPrimary,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'OFF PLANTERS',
                              style: SpTypography.labelSm.copyWith(
                                color: _kBannerTextSoft,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: SpColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('promo-shop'),
                      onTap: () =>
                          _showModuleStub(context, 'Curated collections'),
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
                              'Shop Curated',
                              style: SpTypography.labelMd.copyWith(
                                color: SpColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.arrow_forward,
                              size: 13,
                              color: SpColors.primary,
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
                      'Featured Botanicals',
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
                      color: SpColors.outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tooltip(
                    message: 'Grid view',
                    child: Material(
                      color: SpColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        key: const Key('filter-view'),
                        onTap: () =>
                            _showModuleStub(context, 'Grid / list view'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compactHeader ? 8 : 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: SpColors.hairline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!compactHeader) ...[
                                Text(
                                  'View',
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpColors.primaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              const Icon(
                                Icons.grid_view,
                                size: 14,
                                color: SpColors.primaryContainer,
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
    return Container(
      key: const Key('store-empty'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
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
              color: SpColors.surfaceContainerLow,
            ),
            child: const Icon(
              Icons.yard_outlined,
              size: 26,
              color: SpColors.primaryContainer,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Nothing in this category yet',
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(
              color: _kInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another filter or clear the search.',
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpColors.outline),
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
    final String? modelAsset =
        product.modelAsset ?? ArModelRegistry.assetFor(product.id);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kHairline),
        boxShadow: const [
          BoxShadow(
            color: SpColors.headerShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  product.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: SpColors.surfaceContainerHigh,
                    child: Icon(
                      Icons.yard,
                      size: 32,
                      color: SpColors.outlineVariant,
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Row(
                    children: [
                      _BadgeChip(label: product.badgeLabel),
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
                    color: SpColors.surfaceContainerLowest,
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
                          wishlisted ? Icons.favorite : Icons.favorite_outline,
                          size: 16,
                          color: wishlisted
                              ? SpColors.danger
                              : SpColors.onSurfaceVariant,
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
                      message: 'View in your space',
                      child: Material(
                        color: SpColors.surfaceContainerLowest,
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
                              color: SpColors.primary,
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
                        style: SpTypography.labelSm
                            .copyWith(color: SpColors.onSurfaceVariant),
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
                                color: SpColors.outline,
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
                      color: SpColors.primaryContainer,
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
        color: emphasized
            ? SpColors.primaryContainer
            : SpColors.surfaceContainerLowest.withValues(alpha: 0.94),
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
    return Container(
      key: const Key('store-cart-bar'),
      padding: const EdgeInsets.fromLTRB(12, 11, 11, 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [SpColors.primary, SpColors.primaryContainer],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: SpColors.onPrimary.withValues(alpha: 0.08),
        ),
        boxShadow: const [
          BoxShadow(
            color: SpColors.ctaShadow,
            blurRadius: 24,
            offset: Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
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
            color: SpColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const Key('view-cart'),
              onTap: () => _showModuleStub(context, 'Cart & checkout'),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 14, 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Cart',
                      style: SpTypography.labelMd.copyWith(
                        color: SpColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: SpColors.primary,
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
