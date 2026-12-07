import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/store_controller.dart';
import '../widgets/store_filters.dart';
import '../../../../core/widgets/sp_side_scroller.dart';
import '../../../home/presentation/widgets/home_showcase.dart';
import '../../../shell/presentation/top_actions.dart';
import '../../../orders/cart_screen.dart';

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

    // A Material so cards drawn with Ink show their colours.
    return Material(
      color: _kPageBg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SpTopActionsBar(),
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: bottomClearance),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                              child: SpTatreezBand(
                                  cell: 2,
                                  pattern: SpTatreezPattern.diamond,
                                  tint: SpPal.red),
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
                            const StoreFilterPills(),
                            // The running offers, live (the same strip as home).
                            const HomeOffersStrip(),
                            // A new kind, search, filter or sort starts again from
                            // the first page.
                            _StoreProducts(
                              key: ValueKey(
                                '${state.selectedCategory}|${state.searchQuery}|'
                                '${state.priceBand}|${state.light}|${state.difficulty}|'
                                '${state.sort}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (state.cartItemCount > 0)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: cartBarBottom,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1480),
                          child: _CartBar(
                            countLabel:
                                l10n.storeCartCount(state.cartItemCount),
                            totalLabel: l10n
                                .storeCartTotal(formatPrice(state.cartTotal)),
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

const Color _kPageBg = SpPal.paper;
const Color _kInk = SpPal.ink;
const Color _kHairline = SpPal.ink;
const Color _kMuted = SpPal.muted;
const Color _kChipText = SpPal.ink;
const Color _kNursery = SpPal.red;
const Color _kBannerCount = SpColors.onHeroMuted;

const double _kBottomClearance = 104;
const double _kCartBarGap = 12;
const double _kBottomClearanceWide = 120;
const double _kCartBarBottomWide = 20;

String _categoryLabel(AppLocalizations l10n, StoreCategory c) => switch (c) {
      StoreCategory.allPlants => l10n.localeName == 'ar' ? 'الكل' : 'All',
      StoreCategory.rare =>
        l10n.localeName == 'ar' ? 'نباتات نادرة' : 'Rare plants',
      StoreCategory.trees =>
        l10n.localeName == 'ar' ? 'أشجار مثمرة' : 'Fruit trees',
      StoreCategory.seeds => l10n.localeName == 'ar' ? 'بذور' : 'Seeds',
      StoreCategory.tools =>
        l10n.localeName == 'ar' ? 'أدوات المزارع' : 'Farm tools',
      StoreCategory.fertilizers =>
        l10n.localeName == 'ar' ? 'أسمدة' : 'Fertilizers',
      StoreCategory.indoor => l10n.catIndoor,
      StoreCategory.lowLight => l10n.catLowLight,
      StoreCategory.petFriendly => l10n.catPetFriendly,
      StoreCategory.airPurifying => l10n.catAirPurifying,
      StoreCategory.succulents => l10n.catSucculents,
      StoreCategory.outdoor => l10n.catOutdoor,
      StoreCategory.ceramics => l10n.catCeramics,
      StoreCategory.treatments =>
        l10n.localeName == 'ar' ? 'مبيدات وعلاجات' : 'Treatments',
    };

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
                      onTap: () => showStoreFilters(context),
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

/// The products in the store.
///  - Looking at everything (no kind, search or filter): one row per kind
///    (indoor, outdoor, fruit trees...), each with "See all" that picks it.
///  - A kind, a search or a filter: the first 12, then "Show more".
class _StoreProducts extends ConsumerStatefulWidget {
  const _StoreProducts({super.key});

  @override
  ConsumerState<_StoreProducts> createState() => _StoreProductsState();
}

class _StoreProductsState extends ConsumerState<_StoreProducts> {
  static const _page = 12;
  int _shown = _page;

  /// The kinds, in the order the rows show.
  static const _rows = [
    (StoreCategory.indoor, Icons.chair_outlined),
    (StoreCategory.outdoor, Icons.yard_outlined),
    (StoreCategory.trees, Icons.park_outlined),
    (StoreCategory.rare, Icons.diamond_outlined),
    (StoreCategory.succulents, Icons.grass),
    (StoreCategory.seeds, Icons.grain),
    (StoreCategory.ceramics, Icons.local_florist_outlined),
    (StoreCategory.tools, Icons.content_cut),
    (StoreCategory.fertilizers, Icons.compost),
    (StoreCategory.treatments, Icons.healing_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(storeControllerProvider);
    final controller = ref.read(storeControllerProvider.notifier);
    final products = state.visibleProducts;
    final browsing = state.selectedCategory == StoreCategory.allPlants &&
        state.searchQuery.trim().isEmpty &&
        !state.hasFilters;

    Widget heading(String title, int count, {VoidCallback? onAll}) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: title,
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(
                      text: '  ($count)',
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ]),
                ),
              ),
              if (onAll != null)
                TextButton(
                  onPressed: onAll,
                  style: TextButton.styleFrom(foregroundColor: SpPal.red),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ar ? 'عرض الكل' : 'See all',
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
            ],
          ),
        );

    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: _EmptyState(),
      );
    }

    if (browsing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (kind, _) in _rows)
            if (products.where((p) => p.categoryTags.contains(kind))
                case final list when list.isNotEmpty) ...[
              heading(
                _categoryLabel(l10n, kind),
                list.length,
                onAll: () => controller.setCategory(kind),
              ),
              SpSideScroller(
                height: 262,
                itemCount: list.length,
                itemBuilder: (_, i) =>
                    ProductTileCard(product: list.elementAt(i), width: 190),
              ),
            ],
        ],
      );
    }

    // A kind, a search or a filter: a grid, a page at a time.
    final shown = products.take(_shown).toList();
    final left = products.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(
          state.selectedCategory == StoreCategory.allPlants
              ? (ar ? 'النتائج' : 'Results')
              : _categoryLabel(l10n, state.selectedCategory),
          products.length,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(builder: (context, c) {
            final columns = ((c.maxWidth + 12) / 196).floor().clamp(2, 7);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 262,
              ),
              itemCount: shown.length,
              itemBuilder: (_, i) =>
                  ProductTileCard(product: shown[i], width: double.infinity),
            );
          }),
        ),
        if (left > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Center(
              child: OutlinedButton.icon(
                key: const Key('store-show-more'),
                onPressed: () => setState(() => _shown += _page),
                icon: const Icon(Icons.expand_more),
                label: Text(
                  ar ? 'عرض المزيد (متبقٍ $left)' : 'Show more ($left left)',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SpPal.green,
                  side: const BorderSide(color: SpPal.green, width: 1.4),
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                  textStyle: SpTypography.labelLg
                      .copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
      ],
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
              onTap: () => showCartPopover(context),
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
