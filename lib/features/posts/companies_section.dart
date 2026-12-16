import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_side_scroller.dart';
import '../../core/widgets/sp_tatreez.dart';
import 'company_page.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// The companies and nurseries selling on SmartPlant (GET /companies/public).
final companiesProvider = FutureProvider<List<CompanyProfile>>((ref) async {
  try {
    final rows = await apiSend('GET', '/companies/public') as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        CompanyProfile.fromJson(r)
    ];
  } on ApiException {
    return const [];
  }
});

/// "Our companies" on the home page: a card per company with its logo,
/// city and what it has; a tap opens its page.
class HomeCompanies extends ConsumerWidget {
  const HomeCompanies({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(companiesProvider).value ?? const <CompanyProfile>[];
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _t(context, 'Companies & nurseries', 'الشركات والمشاتل'),
                      style: SpTypography.titleMd.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: SpPal.ink,
                      ),
                    ),
                    Text(
                      _t(context, 'Palestinian companies selling on SmartPlant',
                          'شركات فلسطينية تبيع عبر سمارت بلانت'),
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                key: const Key('home-companies-map'),
                onPressed: () => context.push(AppRoutes.companiesMap),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SpPal.green,
                  side: const BorderSide(color: SpPal.green),
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: const Icon(Icons.map_outlined, size: 20),
                label: Text(
                  _t(context, 'On the map', 'على الخريطة'),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        CompanyGrid(companies: list),
      ],
    );
  }
}

/// Company cards in a row that goes left and right (swipe, drag, mouse
/// wheel or the arrows).
class CompanyGrid extends StatelessWidget {
  const CompanyGrid({super.key, required this.companies, this.padding = 20});

  final List<CompanyProfile> companies;
  final double padding;

  @override
  Widget build(BuildContext context) => SpSideScroller(
        height: CompanyCard.height,
        padding: padding,
        gap: 14,
        itemCount: companies.length,
        itemBuilder: (_, i) => CompanyCard(company: companies[i]),
      );
}

class CompanyCard extends StatelessWidget {
  const CompanyCard({super.key, required this.company, this.width = 320});

  static const double height = 300;

  final CompanyProfile company;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = company;
    return SizedBox(
      width: width,
      child: Material(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('company-card-${c.id}'),
          onTap: () => context.push(AppRoutes.company(c.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Green band with the logo sitting on its edge.
              SizedBox(
                height: 130,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 86,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF24543A), Color(0xFF3B7A50)],
                        ),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: SpTatreezBand(
                        cell: 2,
                        pattern: SpTatreezPattern.diamond,
                        tint: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    PositionedDirectional(
                      start: 16,
                      top: 38,
                      child: _Logo(logo: c.logo, size: 88),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
              ),
              if ((c.city ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: SpPal.muted),
                      const SizedBox(width: 3),
                      Text(
                        c.city!,
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted),
                      ),
                    ],
                  ),
                ),
              if ((c.about ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Text(
                    c.about!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelMd
                        .copyWith(color: SpPal.ink, height: 1.4),
                  ),
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Row(
                  children: [
                    _Stat(icon: Icons.inventory_2_outlined, value: c.products),
                    const SizedBox(width: 14),
                    _Stat(icon: Icons.article_outlined, value: c.posts),
                    const SizedBox(width: 14),
                    _Stat(
                        icon: Icons.favorite, value: c.likes, color: SpPal.red),
                    const Spacer(),
                    Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? 'زيارة الصفحة'
                          : 'Visit',
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        size: 18, color: SpPal.green),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.logo, required this.size});

  final String? logo;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: logo != null
            ? spImage(logo!, fit: BoxFit.cover)
            : Icon(Icons.storefront, color: SpPal.green, size: size * 0.45),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, this.color});

  final IconData icon;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color ?? SpPal.green),
          const SizedBox(width: 3),
          Text(
            '$value',
            style: SpTypography.labelMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
}
