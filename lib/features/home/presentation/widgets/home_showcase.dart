import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_image.dart';
import '../../../../core/widgets/sp_side_scroller.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../orders/application/coupons.dart';
import '../../../orders/coupon_box.dart';
import '../../../seasonal/seasonal_data.dart';
import '../../../shell/application/shell_tab_provider.dart';
import '../../../shell/quick_panels.dart';
import '../../../store/application/reviews_controller.dart';
import '../../../store/application/store_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/widgets/sp_motion.dart';

// The lively part of the home page: a moving banner of ads on top, the
// store's products in colour, the running offers, and "Eye on the land"
// about what the occupation does to Palestinian farmers.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

Widget _heading(
  BuildContext context,
  String title, {
  String? sub,
  String? action,
  VoidCallback? onAction,
}) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SpTypography.titleMd.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: SpPal.ink,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                  ),
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: SpPal.red),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action,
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

// ───────────────────────────── Moving banner ─────────────────────────────

/// Pages that slide on their own every few seconds (and by swiping), with
/// dots under them.
class _AutoCarousel extends StatefulWidget {
  const _AutoCarousel({
    required this.count,
    required this.builder,
    required this.height,
    this.every = const Duration(seconds: 5),
    this.dotColor = SpPal.red,
  });

  final int count;
  final IndexedWidgetBuilder builder;
  final double height;
  final Duration every;
  final Color dotColor;

  @override
  State<_AutoCarousel> createState() => _AutoCarouselState();
}

class _AutoCarouselState extends State<_AutoCarousel> {
  final _pages = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    if (widget.count < 2) return;
    _timer = Timer.periodic(widget.every, (_) {
      if (!mounted || !_pages.hasClients) return;
      final next = (_index + 1) % widget.count;
      _pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(_AutoCarousel old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) {
      if (_index >= widget.count) _index = 0;
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count == 0) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pages,
            itemCount: widget.count,
            onPageChanged: (i) {
              setState(() => _index = i);
              _start(); // a swipe restarts the wait
            },
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: widget.builder(context, i),
            ),
          ),
        ),
        if (widget.count > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.count; i++)
                GestureDetector(
                  onTap: () => _pages.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _index ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? widget.dotColor
                          : widget.dotColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One banner page, like a real ad: a photo fills the slide and a deep
/// colour shade on the text side keeps the words readable. A product
/// packshot ([product]) sits whole on a white card instead.
class _Banner extends StatelessWidget {
  const _Banner({
    required this.color,
    required this.tag,
    required this.title,
    required this.body,
    required this.cta,
    required this.onTap,
    this.photo,
    this.product,
    this.tagIcon,
    this.badge,
  });

  final Color color;
  final String tag;
  final String title;
  final String body;
  final String cta;
  final VoidCallback onTap;

  /// A scene photo that fills the whole slide.
  final String? photo;

  /// A product photo shown whole on a white card at the end side.
  final String? product;
  final IconData? tagIcon;

  /// A big figure beside the product card, like "-25%".
  final String? badge;

  @override
  Widget build(BuildContext context) {
    // A small slide (a phone, or a narrow window beside the side rail)
    // gets smaller words so everything fits.
    return LayoutBuilder(
      builder: (context, box) => _slide(box.maxWidth < 600),
    );
  }

  Widget _slide(bool narrow) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photo != null) spImage(photo!, fit: BoxFit.cover),
            // The shade: solid behind the words, clear over the photo.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: photo != null
                      ? [
                          color,
                          color.withValues(alpha: 0.86),
                          color.withValues(alpha: 0.0),
                        ]
                      : [color, Color.lerp(color, Colors.black, 0.25)!],
                  stops: photo == null
                      ? null
                      : narrow
                          ? const [0.0, 0.55, 1.0]
                          : const [0.0, 0.42, 0.8],
                ),
              ),
            ),
            if (product != null)
              PositionedDirectional(
                end: -36,
                bottom: -56,
                child: _Blob(
                    size: 220, color: Colors.white.withValues(alpha: 0.10)),
              ),
            // Tatreez stitch along the bottom edge.
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: SpTatreezBand(
                cell: 2,
                pattern: SpTatreezPattern.diamond,
                tint: Colors.white.withValues(alpha: 0.28),
              ),
            ),
            Padding(
              padding: narrow
                  ? const EdgeInsets.fromLTRB(16, 12, 14, 18)
                  : const EdgeInsets.fromLTRB(22, 16, 18, 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 11,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (tagIcon != null) ...[
                                Icon(tagIcon, size: 13, color: color),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                tag,
                                style: SpTypography.labelSm.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: narrow ? 6 : 10),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.titleMd.copyWith(
                            color: Colors.white,
                            fontSize: narrow ? 18 : 22,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(color: Color(0x55000000), blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (narrow
                                  ? SpTypography.labelMd
                                  : SpTypography.bodyMd)
                              .copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: narrow ? 8 : 12),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: narrow ? 6 : 8),
                          decoration: BoxDecoration(
                            color: SpPal.amber,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                cta,
                                style: SpTypography.labelLg.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward,
                                  size: 16, color: SpPal.ink),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: narrow ? 6 : 8,
                    child: product == null
                        ? const SizedBox.shrink()
                        : Row(
                            children: [
                              // The product card sits next to the words.
                              Flexible(child: _productCard()),
                              if (badge != null && !narrow)
                                Expanded(
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        badge!,
                                        style: SpTypography.headlineMd.copyWith(
                                          color: SpPal.amber,
                                          fontSize: 64,
                                          fontWeight: FontWeight.w900,
                                          height: 1,
                                        ),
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
          ],
        ),
      ),
    );
  }

  Widget _productCard() => AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: spImage(product!, fit: BoxFit.contain),
          ),
        ),
      );
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// The ads banner above the weather: the running offers, a product on
/// sale, the plant doctor, engineers and what to plant this month. Built
/// from live data, so it changes with the store.
class HomeAdsCarousel extends ConsumerWidget {
  const HomeAdsCarousel({super.key, this.onOpenDoctor});

  final VoidCallback? onOpenDoctor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(myOffersProvider);
    final products = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved && p.stock > 0) p,
    ];
    final sale = [
      for (final p in products)
        if (p.oldPrice != null && p.oldPrice! > p.price) p,
    ];
    final month = DateTime.now().month;
    final season = kSeasonalCalendar[month - 1];

    final slides = <Widget>[
      for (final (i, c) in offers.indexed)
        _Banner(
          color: i.isEven ? const Color(0xFF8E1C24) : const Color(0xFF7A3E0C),
          tag: _t(context, 'Offer', 'عرض'),
          tagIcon: Icons.local_offer,
          title: c.title.of(context),
          body: '${offerCondition(context, c)} · '
              '${_t(context, 'applies on its own', 'بينطبق لحاله بالسلة')}',
          cta: _t(context, 'Shop now', 'تسوّق الآن'),
          photo: 'assets/images/ad_offers.jpg',
          onTap: () => ref.read(shellTabProvider.notifier).go(ShellTab.store),
        ),
      for (final p in sale.take(2))
        _Banner(
          color: const Color(0xFF1F5233),
          tag: _t(context, 'Price drop', 'تخفيض'),
          tagIcon: Icons.trending_down,
          title: p.name,
          body: _t(
            context,
            'Now ${p.priceLabel} instead of ${formatPrice(p.oldPrice!)}',
            'الآن بـ ${p.priceLabel} بدلاً من ${formatPrice(p.oldPrice!)}',
          ),
          cta: _t(context, 'See it', 'عرض'),
          product: p.imageAsset,
          badge:
              ltr('-${((p.oldPrice! - p.price) / p.oldPrice! * 100).round()}%'),
          onTap: () => context.push(AppRoutes.product(p.id)),
        ),
      _Banner(
        color: const Color(0xFF1F3A63),
        tag: _t(context, 'Plant doctor', 'طبيب النباتات'),
        tagIcon: Icons.document_scanner_outlined,
        title: _t(context, 'Is your plant sick?', 'هل نبتتك مريضة؟'),
        body: _t(context, 'Take a photo and know what it has in seconds.',
            'صوّرها واعرف مشكلتها والعلاج المناسب خلال ثوانٍ.'),
        cta: _t(context, 'Check it', 'افحصها'),
        photo: 'assets/images/ad_doctor.jpg',
        onTap: onOpenDoctor ??
            () => ref.read(shellTabProvider.notifier).go(ShellTab.doctor),
      ),
      _Banner(
        color: const Color(0xFF5A3F0E),
        tag: _t(context, 'This month', 'هذا الشهر'),
        tagIcon: Icons.calendar_month_outlined,
        title: _t(context, 'What to plant now', 'ماذا نزرع الآن؟'),
        body: season.plant.of(context),
        cta: _t(context, 'Calendar', 'التقويم'),
        photo: 'assets/images/welcome_1.jpg',
        onTap: () => showSeasonal(context),
      ),
      _Banner(
        color: const Color(0xFF1C4A30),
        tag: _t(context, 'Engineers', 'المهندسون'),
        tagIcon: Icons.engineering_outlined,
        title: _t(context, 'An engineer in your garden', 'مهندس زراعي لحديقتك'),
        body: _t(context, 'Chat for free or book a visit.',
            'تحدّث معه مجاناً أو احجز زيارة.'),
        cta: _t(context, 'Meet them', 'تعرّف عليهم'),
        photo: 'assets/images/welcome_2.jpg',
        onTap: () => context.push(AppRoutes.experts),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LayoutBuilder(
        builder: (context, c) => _AutoCarousel(
          count: slides.length,
          height: c.maxWidth >= 700 ? 230 : 210,
          builder: (_, i) => slides[i],
        ),
      ),
    );
  }
}

// ───────────────────────────── Products ─────────────────────────────

/// Soft colour per kind of product, for the product cards.
Color _tint(StoreProduct p) {
  final t = p.categoryTags;
  if (t.contains(StoreCategory.rare)) return const Color(0xFFEDE3F2);
  if (t.contains(StoreCategory.trees)) return const Color(0xFFE6EBD3);
  if (t.contains(StoreCategory.seeds)) return const Color(0xFFF4EAD2);
  if (t.contains(StoreCategory.tools)) return const Color(0xFFE5E7EA);
  if (t.contains(StoreCategory.treatments)) return const Color(0xFFF6E3E1);
  if (t.contains(StoreCategory.ceramics)) return const Color(0xFFF3E6D3);
  if (t.contains(StoreCategory.succulents)) return const Color(0xFFE9EEDA);
  if (t.contains(StoreCategory.outdoor)) return const Color(0xFFF2EBCF);
  if (t.contains(StoreCategory.lowLight)) return const Color(0xFFE3E8F2);
  return const Color(0xFFDDEBDF);
}

/// GET /products/best-sellers: product id -> pieces sold (orders that were
/// not cancelled), most sold first. Empty when it can't load.
final bestSellersProvider = FutureProvider<Map<String, int>>((ref) async {
  try {
    final rows = await apiSend('GET', '/products/best-sellers') as List;
    return {
      for (final r in rows.cast<Map<String, dynamic>>())
        r['id'] as String: (r['sold'] as num).toInt(),
    };
  } catch (_) {
    return const {};
  }
});

/// Which products a home row shows.
enum HomeRow { all, rare, bestSellers }

/// One row of products on the home page, with its own heading. The page
/// spreads the rows out between its other sections. Rows go left and right
/// (swipe, drag, Shift + wheel or the arrows).
class HomeProductsShowcase extends ConsumerWidget {
  const HomeProductsShowcase({super.key, this.kind = HomeRow.all});

  final HomeRow kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved && p.stock > 0) p,
    ]..sort((a, b) => ref
        .read(productRatingProvider(b.id))
        .average
        .compareTo(ref.read(productRatingProvider(a.id)).average));
    final sold = kind == HomeRow.bestSellers
        ? ref.watch(bestSellersProvider).value ?? const <String, int>{}
        : const <String, int>{};

    final List<StoreProduct> list;
    switch (kind) {
      case HomeRow.all:
        list = all;
      case HomeRow.rare:
        list = [
          for (final p in all)
            if (p.categoryTags.contains(StoreCategory.rare)) p,
        ];
      case HomeRow.bestSellers:
        // What sold most first, then the best rated to fill the row.
        final best = [
          for (final id in sold.keys)
            for (final p in all)
              if (p.id == id) p,
        ];
        for (final p in all) {
          if (best.length >= 10) break;
          if (!best.contains(p)) best.add(p);
        }
        list = best;
    }
    if (list.isEmpty) return const SizedBox.shrink();

    final (title, sub) = switch (kind) {
      HomeRow.all => (
          _t(context, 'From the store', 'من المتجر'),
          _t(context, 'Plants, pots and treatments, delivered to you',
              'نباتات وفخار وعلاجات، توصيل حتى باب منزلك'),
        ),
      HomeRow.rare => (
          _t(context, 'Rare plants', 'نباتات نادرة'),
          _t(context, 'Special plants for collectors',
              'نباتات مميزة لهواة الجمع'),
        ),
      HomeRow.bestSellers => (
          _t(context, 'Best sellers', 'الأكثر مبيعاً'),
          _t(context, 'What our customers buy most', 'الأكثر طلباً من عملائنا'),
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          context,
          '$title (${list.length})',
          sub: sub,
          action: _t(context, 'All', 'الكل'),
          onAction: () =>
              ref.read(shellTabProvider.notifier).go(ShellTab.store),
        ),
        // Phones: one row of smaller cards.
        if (MediaQuery.sizeOf(context).width < 700)
          SpSideScroller(
            height: 214,
            itemCount: list.length,
            itemBuilder: (_, i) => ProductTileCard(
              product: list[i],
              width: 146,
              compact: true,
              sold: kind == HomeRow.bestSellers ? sold[list[i].id] : null,
            ),
          )
        else
          SpSideScroller(
            height: 262,
            itemCount: list.length,
            itemBuilder: (_, i) => ProductTileCard(
              product: list[i],
              width: 190,
              sold: kind == HomeRow.bestSellers ? sold[list[i].id] : null,
            ),
          ),
      ],
    );
  }
}

/// A product card: coloured stage with a round photo, name, rating, price
/// and an add button. Used on the home page and in the store.
class ProductTileCard extends ConsumerWidget {
  const ProductTileCard(
      {super.key,
      required this.product,
      this.width = 172,
      this.sold,
      this.compact = false});

  /// Smaller stage and photo (the phone home's two-row grids).
  final bool compact;

  final StoreProduct product;
  final double width;

  /// Pieces sold, shown as a label on the photo (best sellers row).
  final int? sold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = product;
    final tint = _tint(p);
    final rating = ref.watch(productRatingProvider(p.id));
    final wished = ref.watch(storeControllerProvider).isWishlisted(p.id);
    final off = p.oldPrice != null && p.oldPrice! > p.price
        ? ((p.oldPrice! - p.price) / p.oldPrice! * 100).round()
        : 0;

    return SizedBox(
      width: width,
      child: SpPress(
        child: Material(
          color: SpPal.card,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('home-product-${p.id}'),
            onTap: () => context.push(AppRoutes.product(p.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Coloured stage with a round photo on it.
                Container(
                  height: compact ? 108 : 150,
                  color: tint,
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        start: -30,
                        top: -30,
                        child: _Blob(
                          size: compact ? 80 : 110,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: compact ? 80 : 112,
                          height: compact ? 80 : 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                                color: Colors.white, width: compact ? 3 : 4),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 12,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: spImage(
                            p.imageAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.local_florist,
                              color: SpPal.green,
                            ),
                          ),
                        ),
                      ),
                      if (sold != null && sold! > 0)
                        PositionedDirectional(
                          bottom: 8,
                          start: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: SpPal.amber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.local_fire_department,
                                    size: 13, color: SpPal.ink),
                                const SizedBox(width: 3),
                                Text(
                                  _t(context, '${sold!} sold',
                                      'تم بيع ${sold!}'),
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpPal.ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (off > 0)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: SpPal.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              ltr('-$off%'),
                              style: SpTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: _t(context, 'Favourite', 'المفضلة'),
                          onPressed: () => ref
                              .read(storeControllerProvider.notifier)
                              .toggleWishlist(p.id),
                          icon: SpPopIcon(
                            on: wished,
                            onIcon: Icons.favorite,
                            offIcon: Icons.favorite_border,
                            color: SpPal.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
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
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: SpPal.amber),
                          const SizedBox(width: 2),
                          Text(
                            rating.count == 0
                                ? _t(context, 'New', 'جديد')
                                : '${rating.average.toStringAsFixed(1)} (${rating.count})',
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.priceLabel,
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.green,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Material(
                            color: SpPal.green,
                            shape: const CircleBorder(),
                            child: SpSpinTap(
                              key: Key('home-add-${p.id}'),
                              onTap: () {
                                final added = ref
                                    .read(storeControllerProvider.notifier)
                                    .addToCart(p.id);
                                spSnack(
                                  context,
                                  added
                                      ? _t(context, '${p.name} is in your cart',
                                          'تمت إضافة ${p.name} إلى السلة')
                                      : _t(context, 'No more in stock.',
                                          'لا تتوفر كمية إضافية في المخزون.'),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(7),
                                child: Icon(Icons.add,
                                    size: 18, color: Colors.white),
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
        ),
      ),
    );
  }
}

// ───────────────────────────── Offers ─────────────────────────────

/// The running offers as colourful tickets side by side: cart offers (they
/// apply on their own) and products whose price dropped. Hidden when
/// there are none.
class HomeOffersStrip extends ConsumerWidget {
  const HomeOffersStrip({super.key});

  static const _colors = [
    Color(0xFFA8232B),
    Color(0xFF2F6B3F),
    Color(0xFF2E4A7D),
    Color(0xFF8A4B12),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(myOffersProvider);
    final sale = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved &&
            p.stock > 0 &&
            p.oldPrice != null &&
            p.oldPrice! > p.price)
          p,
    ];
    if (offers.isEmpty && sale.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          context,
          _t(context, 'Offers', 'العروض'),
          sub: _t(context, 'No codes: discounts apply on their own',
              'دون رموز: يُطبَّق الخصم تلقائياً'),
          action: _t(context, 'Details', 'التفاصيل'),
          onAction: () => showOffers(context),
        ),
        LayoutBuilder(builder: (context, box) {
          // Wide screens: tickets side by side filling the row(s).
          final wide = box.maxWidth >= 900;
          final count = offers.length + sale.length;
          final w = box.maxWidth - 40;
          final perRow = wide ? ((w + 12) / 262).floor().clamp(2, 5) : 1;
          final tw =
              wide ? (w - (perRow - 1) * 12) / perRow.clamp(1, count) : 250.0;
          final tickets = [
            for (final (i, c) in offers.indexed)
              _Ticket(
                width: tw,
                gap: wide ? 0 : 12,
                color: _colors[i % _colors.length],
                big: c.valueLabel,
                title: c.title.of(context),
                sub: offerCondition(context, c),
                icon: c.firstOrderOnly
                    ? Icons.celebration_outlined
                    : Icons.shopping_cart_outlined,
                onTap: () => showOffers(context),
              ),
            for (final p in sale)
              _Ticket(
                width: tw,
                gap: wide ? 0 : 12,
                color: const Color(0xFF24543A),
                big: ltr(
                    '-${((p.oldPrice! - p.price) / p.oldPrice! * 100).round()}%'),
                title: p.name,
                sub: _t(
                    context,
                    '${p.priceLabel} instead of ${formatPrice(p.oldPrice!)}',
                    '${p.priceLabel} بدلاً من ${formatPrice(p.oldPrice!)}'),
                image: p.imageAsset,
                onTap: () => context.push(AppRoutes.product(p.id)),
              ),
          ];
          if (wide) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(spacing: 12, runSpacing: 12, children: [
                for (final t in tickets) SizedBox(height: 150, child: t),
              ]),
            );
          }
          return SizedBox(
            height: 150,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: tickets,
            ),
          );
        }),
      ],
    );
  }
}

/// A coupon-like card: big value, a notch line, title and condition.
class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.color,
    required this.big,
    required this.title,
    required this.sub,
    required this.onTap,
    this.icon,
    this.image,
    this.width = 250,
    this.gap = 12,
  });

  final double width;
  final double gap;
  final Color color;
  final String big;
  final String title;
  final String sub;
  final IconData? icon;
  final String? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: gap),
      child: SizedBox(
        width: width,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                PositionedDirectional(
                  end: -30,
                  bottom: -40,
                  child: _Blob(
                    size: 120,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            big,
                            style: SpTypography.headlineMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              height: 1,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: image != null
                                ? spImage(
                                    image!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.local_florist,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(icon, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Dashed "tear here" line.
                      Row(
                        children: [
                          for (var i = 0; i < 22; i++)
                            Expanded(
                              child: Container(
                                height: 1.5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1.5),
                                color: i.isEven
                                    ? Colors.white.withValues(alpha: 0.5)
                                    : Colors.transparent,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelLg.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelSm.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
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

// ───────────────────────────── Eye on the land ─────────────────────────────

/// What the occupation does to Palestinian farmers and their land, as
/// documented by the UN and human-rights groups. Each card names where it
/// comes from.
class HomeLandWatch extends ConsumerWidget {
  const HomeLandWatch({super.key});

  static const _facts = [
    (
      icon: Icons.local_fire_department_outlined,
      en: 'Olive trees cut and burned',
      ar: 'قلع وحرق أشجار الزيتون',
      bodyEn: 'Every harvest season the UN records settler attacks on '
          'farmers and their olive trees: cutting, burning and stealing the crop.',
      bodyAr: 'توثّق الأمم المتحدة في كل موسم قطاف اعتداءات المستوطنين على '
          'المزارعين وأشجار الزيتون: قطعاً وحرقاً وسرقةً للمحصول.',
      sourceEn: 'UN OCHA, Protection of Civilians reports',
      sourceAr: 'الأمم المتحدة (OCHA)، تقارير حماية المدنيين',
    ),
    (
      icon: Icons.fence_outlined,
      en: 'Locked out of their own land',
      ar: 'منع المزارعين من الوصول إلى أراضيهم',
      bodyEn: 'Farmers with land behind the Wall need permits, and the '
          'agricultural gates open only on some days and hours.',
      bodyAr:
          'يحتاج المزارعون الذين تقع أراضيهم خلف الجدار إلى تصاريح، والبوابات '
              'الزراعية لا تُفتح إلا في أيام وساعات محدودة.',
      sourceEn: 'UN OCHA, the Barrier and access reports',
      sourceAr: 'الأمم المتحدة (OCHA)، تقارير الجدار والوصول',
    ),
    (
      icon: Icons.agriculture_outlined,
      en: 'Land taken, farm buildings demolished',
      ar: 'مصادرة الأراضي وهدم المنشآت الزراعية',
      bodyEn: 'Farmland is seized, and wells, barns and irrigation lines '
          'in Area C are demolished for "lacking permits".',
      bodyAr: 'مصادرة أراضٍ زراعية، وهدم آبار ومنشآت وخطوط ري في المناطق (ج) '
          'بحجة "عدم الترخيص".',
      sourceEn: 'UN OCHA demolitions data; B\'Tselem',
      sourceAr: 'بيانات الهدم من OCHA؛ منظمة بتسيلم',
    ),
    (
      icon: Icons.water_drop_outlined,
      en: 'Water kept from farmers',
      ar: 'الحرمان من المياه',
      bodyEn: 'Israel controls most water sources in the West Bank; '
          'Palestinian farmers get far less and pay more for it.',
      bodyAr:
          'يسيطر الاحتلال على معظم مصادر المياه في الضفة الغربية، ويحصل المزارع '
              'الفلسطيني على كميات أقل بكثير بتكلفة أعلى.',
      sourceEn: 'Amnesty International; B\'Tselem',
      sourceAr: 'منظمة العفو الدولية؛ منظمة بتسيلم',
    ),
    (
      icon: Icons.grass_outlined,
      en: 'Gaza\'s farmland razed',
      ar: 'تجريف أراضي غزة الزراعية',
      bodyEn: 'Satellite assessments show most of Gaza\'s farmland, '
          'orchards and greenhouses damaged or destroyed in the war.',
      bodyAr: 'تُظهر صور الأقمار الصناعية أن معظم أراضي غزة الزراعية '
          'وبساتينها ودفيئاتها تضررت أو دُمّرت خلال الحرب.',
      sourceEn: 'UN FAO and UNOSAT assessments',
      sourceAr: 'تقييمات الفاو (FAO) ويونوسات (UNOSAT)',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = _ar(context);
    final news = ref.watch(landNewsProvider).value ?? const <LandNews>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          context,
          _t(context, 'Eye on the land', 'عين على الأرض'),
          sub: news.isNotEmpty
              ? _t(
                  context,
                  'Farming and agricultural wells · tap to read the full story',
                  'أخبار الزراعة والآبار الزراعية · اضغط لقراءة الخبر كاملاً')
              : _t(
                  context,
                  'What the occupation does to Palestinian farmers',
                  'اعتداءات الاحتلال على المزارع الفلسطيني وأرضه',
                ),
        ),
        // Live news from an official source; the facts below are the
        // fallback when the news can't load.
        if (news.isNotEmpty)
          LayoutBuilder(
            builder: (context, c) => _AutoCarousel(
              count: news.length,
              height: c.maxWidth >= 700 ? 250 : 280,
              every: const Duration(seconds: 7),
              dotColor: SpPal.ink,
              builder: (context, i) => _NewsCard(item: news[i]),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, c) => _AutoCarousel(
              count: _facts.length,
              height: c.maxWidth >= 700 ? 230 : 250,
              every: const Duration(seconds: 7),
              dotColor: SpPal.ink,
              builder: (context, i) {
                final f = _facts[i];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/olive_1.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: SpPal.ink),
                      ),
                      // Dark veil so the words read on the photo.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xB31F1B16), Color(0xF21F1B16)],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: SpPal.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(f.icon,
                                      color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    ar ? f.ar : f.en,
                                    style: SpTypography.titleMd.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SpTatreezBand(
                              cell: 2,
                              pattern: SpTatreezPattern.diamond,
                              tint: Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Text(
                                ar ? f.bodyAr : f.bodyEn,
                                style: SpTypography.bodyMd.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  height: 1.55,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.menu_book_outlined,
                                    size: 14, color: Colors.white60),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${_t(context, 'Source', 'المصدر')}: '
                                    '${ar ? f.sourceAr : f.sourceEn}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SpTypography.labelSm
                                        .copyWith(color: Colors.white60),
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
              },
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── News ─────────────────────────────

/// One news story about Palestinian farming.
class LandNews {
  const LandNews({
    required this.title,
    required this.summary,
    required this.link,
    this.image,
    this.date,
    required this.source,
  });

  final String title;
  final String summary;
  final String link;
  final String? image;
  final DateTime? date;
  final String source;
}

/// GET /news from our server: the 3 latest stories about Palestinian
/// farming and agricultural wells, from any outlet. Empty when it can't load.
final landNewsProvider = FutureProvider<List<LandNews>>((ref) async {
  try {
    final rows = await apiSend('GET', '/news') as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        LandNews(
          title: r['title'] as String,
          summary: r['summary'] as String? ?? '',
          link: r['link'] as String,
          image: r['image'] as String?,
          date: DateTime.tryParse(r['date'] as String? ?? '')?.toLocal(),
          source: r['source'] as String? ?? '',
        ),
    ];
  } catch (_) {
    return const [];
  }
});

/// A story: photo, title, two lines of summary, date and source. A tap opens
/// the full story on the source's website.
class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item});

  final LandNews item;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(item.link),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      spSnack(
          context, _t(context, "Couldn't open the story.", 'تعذّر فتح الخبر.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = item.date == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(item.date!);
    return SpPress(
        child: Material(
      color: SpPal.ink,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('news-${item.link.hashCode}'),
        onTap: () => _open(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.image != null)
              Image.network(
                '$kApiBase${item.image}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/olive_1.jpg',
                  fit: BoxFit.cover,
                ),
              )
            else
              Image.asset('assets/images/olive_1.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x331F1B16), Color(0xF21F1B16)],
                  stops: [0.0, 0.62],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: SpPal.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.public, size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          item.source,
                          style: SpTypography.labelSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.titleMd.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.bodyMd.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          date,
                          style: SpTypography.labelSm
                              .copyWith(color: Colors.white60),
                        ),
                      ),
                      Text(
                        _t(context, 'Read the full story', 'اقرأ الخبر كاملاً'),
                        style: SpTypography.labelLg.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.open_in_new,
                          size: 16, color: Colors.white),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
