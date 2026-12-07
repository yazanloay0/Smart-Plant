import 'package:latlong2/latlong.dart';

import '../../core/geo/places.dart';
import '../delivery/delivery_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/session/session_provider.dart';
import '../experts/application/chat_controller.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_profile_layout.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/store_controller.dart';
import 'companies_section.dart';
import 'posts.dart';
import '../auth/presentation/account_gate.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// A company's public page (GET /companies/:id/public).
class CompanyProfile {
  const CompanyProfile({
    required this.id,
    required this.name,
    this.city,
    this.phone,
    this.address,
    this.about,
    this.logo,
    this.products = 0,
    this.posts = 0,
    this.likes = 0,
    this.lat,
    this.lng,
  });

  /// The pin the company put on the map (null if it didn't yet).
  final double? lat;
  final double? lng;

  /// Where to show it: its pin, or the middle of its city.
  LatLng? get point {
    if (lat != null && lng != null) return LatLng(lat!, lng!);
    final city = (this.city ?? '').trim();
    if (city.isEmpty) return null;
    return kCityCenters[city];
  }

  /// True when the place is the company's own pin, not a city guess.
  bool get exactPin => lat != null && lng != null;

  final String id;
  final String name;
  final String? city;
  final String? phone;
  final String? address;
  final String? about;
  final String? logo;
  final int products;
  final int posts;

  /// Likes on all the company's posts.
  final int likes;

  factory CompanyProfile.fromJson(Map<String, dynamic> j) => CompanyProfile(
        id: j['id'] as String,
        name: j['name'] as String,
        city: j['city'] as String?,
        phone: j['phone'] as String?,
        address: j['address'] as String?,
        about: j['about'] as String?,
        logo: j['logo'] as String?,
        products: (j['products'] as num?)?.toInt() ?? 0,
        posts: (j['posts'] as num?)?.toInt() ?? 0,
        likes: (j['likes'] as num?)?.toInt() ?? 0,
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
      );
}

final companyProfileProvider =
    FutureProvider.family<CompanyProfile?, String>((ref, id) async {
  try {
    final j =
        await apiSend('GET', '/companies/$id/public') as Map<String, dynamic>;
    return CompanyProfile.fromJson(j);
  } on ApiException {
    return null;
  }
});

/// The company's page: a cover with its logo and numbers, what it says
/// about itself, then its posts (with likes and comments) and its products.
class CompanyPage extends ConsumerStatefulWidget {
  const CompanyPage({super.key, required this.companyId});

  final String companyId;

  @override
  ConsumerState<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends ConsumerState<CompanyPage> {
  bool _showProducts = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(companyProfileProvider(widget.companyId));
    final posts = ref.watch(companyPostsProvider(widget.companyId)).value ??
        const <Post>[];

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: profile.when(
          loading: () => const Center(
              child: CircularProgressIndicator(color: SpPal.green)),
          error: (_, __) => const SizedBox.shrink(),
          data: (c) {
            if (c == null) {
              return SpSubPage(
                title: _t(context, 'Company', 'الشركة'),
                children: [
                  SpEmptyState(
                    icon: Icons.storefront_outlined,
                    title: _t(context, 'Company not found', 'الشركة غير موجودة'),
                    body: '',
                  ),
                ],
              );
            }
            final products = [
              for (final p in ref.watch(storeControllerProvider).products)
                if (p.approved && p.nursery == c.name) p,
            ];
            // The cover: the latest post photo, else a product photo.
            final cover =
                posts.map((p) => p.imageUrl).whereType<String>().firstOrNull ??
                    products.map((p) => p.imageAsset).firstOrNull;
            final others = [
              for (final o in ref.watch(companiesProvider).value ??
                  const <CompanyProfile>[])
                if (o.id != c.id) o,
            ];
            return RefreshIndicator(
              color: SpPal.green,
              onRefresh: () async {
                ref.invalidate(companyProfileProvider(widget.companyId));
                ref.invalidate(companyPostsProvider(widget.companyId));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 32),
                child: SpProfileLayout(
                  side: [
                    _Header(
                      company: c,
                      cover: cover,
                      productCount: products.length,
                      postCount: posts.length,
                      onBack: () => spPopOrHome(context),
                    ),
                    if ((c.about ?? '').isNotEmpty ||
                        (c.address ?? '').isNotEmpty ||
                        c.point != null)
                      _AboutCard(company: c),
                  ],
                  main: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _Tab(
                              icon: Icons.article_outlined,
                              label:
                                  '${_t(context, 'Posts', 'المنشورات')} (${posts.length})',
                              selected: !_showProducts,
                              onTap: () =>
                                  setState(() => _showProducts = false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Tab(
                              icon: Icons.inventory_2_outlined,
                              label:
                                  '${_t(context, 'Products', 'المنتجات')} (${products.length})',
                              selected: _showProducts,
                              onTap: () => setState(() => _showProducts = true),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _showProducts
                          ? _ProductsGrid(products: products)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (posts.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 24),
                                    child: Text(
                                      _t(context, 'No posts yet.',
                                          'لا توجد منشورات بعد.'),
                                      textAlign: TextAlign.center,
                                      style: SpTypography.bodyMd
                                          .copyWith(color: SpPal.muted),
                                    ),
                                  ),
                                for (final p in posts)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: PostCard(post: p),
                                  ),
                              ],
                            ),
                    ),
                  ],
                  bottom: [
                    if (others.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                        child: Text(
                          _t(context, 'Other companies', 'شركات أخرى'),
                          style: SpTypography.titleMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      CompanyGrid(companies: others, padding: 16),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.company,
    required this.cover,
    required this.productCount,
    required this.postCount,
    required this.onBack,
  });

  final CompanyProfile company;
  final String? cover;
  final int productCount;
  final int postCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = company;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final coverH = wide ? 210.0 : 160.0;
    const logo = 96.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: spInkCard(radius: 22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: coverH + logo / 2,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Cover photo under a green veil.
                SizedBox(
                  height: coverH,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Color(0xFF24543A)),
                      if (cover != null) spImage(cover!, fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xB324543A), Color(0xF224543A)],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: SpTatreezBand(
                          cell: 2.5,
                          pattern: SpTatreezPattern.diamond,
                          tint: Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: 4,
                  top: 4,
                  child: Material(
                    color: Colors.black26,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  top: coverH - logo / 2,
                  child: Container(
                    width: logo,
                    height: logo,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: c.logo != null
                        ? spImage(c.logo!, fit: BoxFit.cover)
                        : const Icon(Icons.storefront,
                            color: SpPal.green, size: 44),
                  ),
                ),
                PositionedDirectional(
                  end: 16,
                  top: coverH + 10,
                  child: _MessageButton(company: c),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        c.name,
                        style: SpTypography.titleMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 21,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: SpPal.green, size: 20),
                  ],
                ),
                if ((c.city ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: SpPal.muted),
                        const SizedBox(width: 4),
                        Text(
                          c.city!,
                          style:
                              SpTypography.labelMd.copyWith(color: SpPal.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            child: Row(
              children: [
                _Count(
                  value: productCount,
                  label: _t(context, 'Products', 'منتج'),
                  icon: Icons.inventory_2_outlined,
                ),
                _Count(
                  value: postCount,
                  label: _t(context, 'Posts', 'منشور'),
                  icon: Icons.article_outlined,
                ),
                _Count(
                  value: c.likes,
                  label: _t(context, 'Likes', 'إعجاب'),
                  icon: Icons.favorite,
                  color: SpPal.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Message us": opens the in-app chat with the company. Customers and the
/// admin only; the company itself and other staff don't see it.
class _MessageButton extends ConsumerStatefulWidget {
  const _MessageButton({required this.company});

  final CompanyProfile company;

  @override
  ConsumerState<_MessageButton> createState() => _MessageButtonState();
}

class _MessageButtonState extends ConsumerState<_MessageButton> {
  bool _opening = false;

  Future<void> _open() async {
    final session = ref.read(sessionProvider);
    if (session.token == null) {
      showAccountSheet(context,
          why: _t(context, 'Sign in to message the company.',
              'سجّل الدخول أو أنشئ حساباً لمراسلة الشركة.'));
      return;
    }
    setState(() => _opening = true);
    final id = await ref
        .read(chatProvider.notifier)
        .openCompanyThread(widget.company.id);
    if (!mounted) return;
    setState(() => _opening = false);
    if (id == null) {
      spSnack(context,
          _t(context, "Couldn't open the chat.", 'تعذّر فتح المحادثة.'));
      return;
    }
    context.push(AppRoutes.chat(id));
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(sessionProvider).role;
    if (role != SessionRole.customer && role != SessionRole.admin) {
      return const SizedBox.shrink();
    }
    return SpInkButton(
      key: const Key('company-message'),
      label: _opening
          ? _t(context, 'Opening…', 'جارٍ الفتح…')
          : _t(context, 'Message us', 'راسلنا'),
      icon: Icons.chat_bubble_outline,
      onPressed: _opening ? null : _open,
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.value,
    required this.label,
    required this.icon,
    this.color = SpPal.green,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 5),
                  Text(
                    '$value',
                    style: SpTypography.titleMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Text(
                label,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
      );
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.company});

  final CompanyProfile company;

  @override
  Widget build(BuildContext context) {
    final c = company;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 17, color: SpPal.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                ),
              ),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: spInkCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t(context, 'About', 'عن الشركة'),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          if ((c.about ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              c.about!,
              style:
                  SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.6),
            ),
          ],
          if ((c.address ?? '').isNotEmpty)
            line(Icons.location_on_outlined, c.address!),
          if ((c.phone ?? '').isNotEmpty)
            line(Icons.phone_outlined, ltr(c.phone!)),
          if (c.point != null) ...[
            const SizedBox(height: 12),
            DeliveryMap(
              key: const Key('company-page-map'),
              height: 180,
              interactive: false,
              showWarehouse: false,
              zoom: c.exactPin ? 15 : 12,
              pins: [MapPin(point: c.point!, kind: MapPinKind.shop)],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const Key('company-page-map-open'),
                onPressed: () =>
                    context.push('${AppRoutes.companiesMap}?id=${c.id}'),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(_t(
                    context, 'Open the companies map', 'فتح خريطة الشركات')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SpPal.green : SpPal.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? SpPal.green : kSpLine),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 17, color: selected ? Colors.white : SpPal.green),
              const SizedBox(width: 6),
              Text(
                label,
                style: SpTypography.labelLg.copyWith(
                  color: selected ? Colors.white : SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductsGrid extends StatelessWidget {
  const _ProductsGrid({required this.products});

  final List<StoreProduct> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          _t(context, 'No products on sale yet.', 'لا توجد منتجات معروضة بعد.'),
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final perRow = c.maxWidth >= 860
            ? 4
            : c.maxWidth >= 640
                ? 3
                : 2;
        final w = (c.maxWidth - (perRow - 1) * 12) / perRow;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final p in products)
              SizedBox(
                width: w,
                child: Material(
                  color: SpPal.card,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.product(p.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: ColoredBox(
                            color: Colors.white,
                            child: spImage(p.imageAsset, fit: BoxFit.cover),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SpTypography.labelLg.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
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
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
