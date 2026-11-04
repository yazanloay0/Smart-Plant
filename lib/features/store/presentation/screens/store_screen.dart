import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/store_controller.dart';

/// Store tab - Flutter port of the `smart_planet_plant_store_marketplace`
/// mock: fixed-style header, "Find Your Plant" title + scan-to-buy, search,
/// category chip row, sort pills, dark promo banner, "Featured Botanicals"
/// grid (6 seeded products verbatim) and a sticky cart bar above the nav.
///
/// State lives in [storeControllerProvider]; this screen is a pure
/// reflection of it. The chip counter is derived ("6 items"), NOT the
/// mock's static "124 items" - filters and search must stay honest.
///
/// Keys for every test target; every dead-end control (sort pills, promo,
/// checkout, tune, bell/avatar) is an honest SnackBar stub.
class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key, required this.onOpenAiDoctor});

  /// Cross-tab wire: the mock's scan-to-buy lands on the AI Doctor tab,
  /// same contract as the home dashboard's "Scan My Plant".
  final VoidCallback onOpenAiDoctor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StoreState state = ref.watch(storeControllerProvider);
    final StoreController controller =
        ref.read(storeControllerProvider.notifier);

    return Container(
      color: _kPageBg,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              // Clearance for the floating nav (106) + the sticky cart bar.
              padding: const EdgeInsets.only(bottom: _kBottomClearance),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StoreHeader(cartItemCount: state.cartItemCount),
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
            // Sticky cart bar floating right above the bottom nav sheet.
            Positioned(
              left: 16,
              right: 16,
              bottom: _kCartBarBottom,
              child: _CartBar(
                countLabel: state.cartCountLabel,
                totalLabel: state.cartTotalLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -- Feature-local palette (verbatim from the store mock's Tailwind hexes) --
const Color _kPageBg = Color(0xFFFAFBF9);
const Color _kInk = Color(0xFF14231B);
const Color _kHairline = Color(0xFFEBEFE9);
const Color _kSearchBorder = Color(0xFFE2E8E0);
const Color _kMuted = Color(0xFF8A948E);
const Color _kChipText = Color(0xFF2C3E34);
const Color _kChipSelectedBg = Color(0xFF1B4332);
const Color _kNursery = Color(0xFF52796F);
const Color _kBannerBg = Color(0xFF173626);
const Color _kBannerBorder = Color(0xFF27533C);
const Color _kBannerGlow = Color(0x402D6A4F); // #2d6a4f @ 40%
const Color _kBannerAccent = Color(0xFF52B788);
const Color _kBannerTextSoft = Color(0xFFB7E4C7);
const Color _kBannerChipText = Color(0xFFD8F3DC);
const Color _kBannerCount = Color(0xFF95D5B2);
const Color _kStarAmber = Color(0xFFE8A13A);

// Geometry: the shell nav is 106 dp tall and floats 10 dp off the bottom;
// the cart bar sits 12 dp above it, and scrollable content clears both.
const double _kBottomClearance = 190;
const double _kCartBarBottom = 118;

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';
const String _kAvatarAsset = 'assets/images/avatar_elena.png';

/// Honest SnackBar stub for controls whose feature module ships later -
/// same contract as the home dashboard.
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

// -- Header ---------------------------------------------------------------

/// Same header anatomy as the home dashboard, but the breadcrumb reads
/// "Store" with a storefront glyph and the bag badge is store-owned.
class _StoreHeader extends ConsumerWidget {
  const _StoreHeader({required this.cartItemCount});

  final int cartItemCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void stub(String module) => _showModuleStub(context, module);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          Image.asset(
            _kLogoAsset,
            height: 32,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.local_florist,
              size: 28,
              color: SpColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Planet',
                  style: SpTypography.titleMd.copyWith(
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
                    Text(
                      'Store',
                      style: SpTypography.labelSm
                          .copyWith(color: SpColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _HeaderRoundButton(
            key: const Key('store-bell'),
            icon: Icons.notifications_outlined,
            semanticLabel: 'Notifications',
            showDot: true,
            onPressed: () => stub('Notifications'),
          ),
          _HeaderRoundButton(
            key: const Key('store-cart'),
            icon: Icons.shopping_bag_outlined,
            semanticLabel: 'Shopping cart',
            badgeLabel: '$cartItemCount',
            onPressed: () => stub('Cart & checkout'),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              key: const Key('store-avatar'),
              onTap: () => stub('Profile'),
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
  }
}

/// 44 dp round header button with optional presence dot or count badge -
/// mirrors the home header's garnish buttons.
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

// -- Title block + search ---------------------------------------------------

/// "CURATED MARKETPLACE" eyebrow, "Find Your Plant" headline and the round
/// scan-to-buy button from the mock's title row.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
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
                  style: SpTypography.headlineMd.copyWith(
                    color: _kInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: _kPageBg,
            shape: const CircleBorder(),
            child: InkWell(
              key: const Key('store-scan'),
              onTap: onScan,
              customBorder: const CircleBorder(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _kHairline),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.center_focus_strong,
                  size: 20,
                  color: SpColors.primaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded search field + the dark-green tune button docked inside it.
/// Owns its [TextEditingController] (a per-build controller would reset the
/// cursor on every state rebuild); external query changes stay synced via
/// [didUpdateWidget].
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
    // Keep the field in sync if the state ever resets the query externally.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.centerRight,
          children: [
            TextField(
              key: const Key('store-search-field'),
              onChanged: widget.onChanged,
              controller: _controller,
              style: SpTypography.bodyMd.copyWith(color: SpColors.onSurface),
              decoration: InputDecoration(
                hintText: 'Search plants, ceramic pots, care tools...',
                hintStyle: SpTypography.bodyMd.copyWith(color: _kMuted),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 20,
                  color: SpColors.outline,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                filled: true,
                fillColor: Colors.white,
                border: _searchBorder(),
                enabledBorder: _searchBorder(),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: SpColors.primary),
                ),
              ),
            ),
            Positioned(
              right: 6,
              child: Material(
                color: SpColors.primaryContainer,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const Key('store-tune'),
                  onTap: () => _showModuleStub(context, 'Advanced filters'),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.tune,
                      size: 17,
                      color: SpColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _searchBorder() => OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: _kSearchBorder),
      );
}

// -- Category chips ---------------------------------------------------------

/// Icon per chip, exactly where the mock mounts one (All Plants, Low Light,
/// Pet Friendly, Air Purifying); the rest are text-only.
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
              color: isSelected ? _kChipSelectedBg : Colors.white,
              shape: const StadiumBorder(
                side: BorderSide(color: _kSearchBorder),
              ),
              child: InkWell(
                key: Key('category-${category.name}'),
                onTap: () => onSelect(category),
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: 15,
                          color: isSelected
                              ? SpColors.onPrimary
                              : _kNursery,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        category.label,
                        style: SpTypography.labelMd.copyWith(
                          color: isSelected ? Colors.white : _kChipText,
                          fontWeight: FontWeight.w500,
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

// -- Sort pills -------------------------------------------------------------

/// The four decorative filter pills under the chip row. They have no
/// destination in the design, so each is an honest stub.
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
              color: Colors.white,
              shape: const StadiumBorder(
                side: BorderSide(color: Color(0xFFE8EDE5)),
              ),
              child: InkWell(
                key: Key('filter-pill-$index'),
                onTap: () => _showModuleStub(context, 'Refined filtering'),
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$label: ',
                        style:
                            SpTypography.labelSm.copyWith(color: _kChipText),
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

// -- Promo banner -----------------------------------------------------------

/// Dark botanical banner from the mock: "Limited Offer / Ends Sunday" chips,
/// "Spring Botanical Sale" headline, soft copy and the white CTA.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Container(
        decoration: BoxDecoration(
          color: _kBannerBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBannerBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22173626),
              blurRadius: 24,
              offset: Offset(0, 8),
              spreadRadius: -6,
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Decorative corner glow + watermark glyph (mock's blur blob).
            Positioned(
              right: -40,
              bottom: -40,
              child: Container(
                width: 176,
                height: 176,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kBannerGlow,
                ),
              ),
            ),
            const Positioned(
              right: 12,
              top: 10,
              child: Icon(
                Icons.yard,
                size: 84,
                color: Color(0x3352B788),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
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
                            const SizedBox(width: 4),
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
                      const SizedBox(width: 8),
                      Text(
                        'Ends Sunday',
                        style: SpTypography.labelSm
                            .copyWith(color: _kBannerCount),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Spring Botanical Sale',
                    style: SpTypography.headlineMd.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Up to 25% off beginner air purifiers with hand-crafted '
                    'ceramic planter included.',
                    style:
                        SpTypography.labelMd.copyWith(color: _kBannerTextSoft),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      key: const Key('promo-shop'),
                      onTap: () =>
                          _showModuleStub(context, 'Curated collections'),
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Shop Curated',
                              style: SpTypography.labelMd.copyWith(
                                color: _kBannerBg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward,
                              size: 13,
                              color: _kBannerBg,
                            ),
                          ],
                        ),
                      ),
                    ),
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

// -- Featured botanicals grid ------------------------------------------------

/// "Featured Botanicals" section: header row with the derived item counter
/// and the product grid (or the honest empty state when a filter/search
/// combination matches nothing).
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Featured Botanicals',
                  style: SpTypography.headlineMd.copyWith(
                    color: _kInk,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                itemsCountLabel,
                style:
                    SpTypography.labelSm.copyWith(color: SpColors.outline),
              ),
              const SizedBox(width: 12),
              InkWell(
                key: const Key('filter-view'),
                onTap: () => _showModuleStub(context, 'Grid / list view'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Filter View',
                        style: SpTypography.labelSm.copyWith(
                          color: SpColors.primaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.grid_view,
                        size: 14,
                        color: SpColors.primaryContainer,
                      ),
                    ],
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
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                // Image absorbs the leftover height (Expanded inside the
                // card), so this ratio only sets the copy block's share.
                childAspectRatio: 0.66,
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
      ),
    );
  }
}

/// Honest empty state for chip/search combinations with no matches
/// (e.g. "Succulents" - the seeded catalog has none yet).
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('store-empty'),
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kHairline),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.yard,
            size: 40,
            color: SpColors.outlineVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Nothing in this category yet',
            style: SpTypography.titleMd.copyWith(color: _kInk),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another filter or clear the search.',
            style: SpTypography.bodyMd.copyWith(color: SpColors.outline),
          ),
        ],
      ),
    );
  }
}

/// One grid card: photo with badge chips + heart, nursery, name, rating row,
/// price row (with struck-through original when discounted) and the dark
/// "+" button.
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- Photo with garnishes (flexes to fill the grid cell) -------
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox.expand(
                    child: Image.asset(
                      product.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => ColoredBox(
                        color: SpColors.surfaceContainerHigh,
                        child: Icon(
                          Icons.yard,
                          size: 32,
                          color: SpColors.outlineVariant,
                        ),
                      ),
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
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: Key('wishlist-${product.id}'),
                    onTap: onToggleWishlist,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Icon(
                        wishlisted ? Icons.favorite : Icons.favorite_outline,
                        size: 16,
                        color: wishlisted
                            ? const Color(0xFFD96C6C)
                            : SpColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            ),
          ),
          // -- Copy -------------------------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.nursery,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelSm.copyWith(color: _kNursery),
                ),
                const SizedBox(height: 2),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    color: _kInk,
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
                const SizedBox(height: 6),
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
                          width: 28,
                          height: 28,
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

/// Tiny rounded chip for the corner garnishes ("Best Seller", "-19%").
class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, this.emphasized = false});

  final String label;

  /// Discount chips get the dark fill; regular badges stay frosted.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: emphasized ? SpColors.primaryContainer : Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: SpTypography.labelSm.copyWith(
          color: emphasized ? Colors.white : _kInk,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

// -- Sticky cart bar ----------------------------------------------------------

/// The mock's fixed cart bar: bag icon, "2 items in cart" + "$62.00 total"
/// and a white "View Cart" pill - live-derived from [StoreState].
class _CartBar extends StatelessWidget {
  const _CartBar({required this.countLabel, required this.totalLabel});

  final String countLabel;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('store-cart-bar'),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kHairline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F173626),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: SpColors.surfaceContainerLow,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 20,
              color: SpColors.primaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  countLabel,
                  style: SpTypography.labelMd.copyWith(
                    color: _kInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  totalLabel,
                  style:
                      SpTypography.labelSm.copyWith(color: SpColors.outline),
                ),
              ],
            ),
          ),
          Material(
            color: _kBannerBg,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              key: const Key('view-cart'),
              onTap: () =>
                  _showModuleStub(context, 'Cart & checkout'),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Cart',
                      style: SpTypography.labelMd.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward,
                      size: 13,
                      color: Colors.white,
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
