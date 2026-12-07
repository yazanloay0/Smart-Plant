import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../core/geo/places.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_tatreez.dart';
import 'companies_section.dart';
import 'company_page.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// Palestine, for when there is nothing to frame yet.
const LatLng _westBank = LatLng(32.0, 35.2);

/// "Companies on the map": every company and nursery selling on
/// SmartPlant as a pin with its logo. A tap on a pin or on the list shows
/// the company and opens its page. `?id=` opens with that company chosen.
class CompaniesMapScreen extends ConsumerStatefulWidget {
  const CompaniesMapScreen({super.key});

  @override
  ConsumerState<CompaniesMapScreen> createState() => _CompaniesMapScreenState();
}

class _CompaniesMapScreenState extends ConsumerState<CompaniesMapScreen> {
  final _map = MapController();
  String? _selected;
  String _city = '';
  bool _ready = false;
  bool _usedQuery = false;

  void _select(CompanyProfile c, {bool move = true}) {
    setState(() => _selected = c.id);
    final p = c.point;
    if (move && p != null && _ready) {
      _map.move(p, c.exactPin ? 15 : 13);
    }
  }

  void _frame(List<CompanyProfile> list) {
    if (!_ready) return;
    final points = [
      for (final c in list)
        if (c.point != null) c.point!
    ];
    if (points.isEmpty) return;
    if (points.toSet().length == 1) {
      _map.move(points.first, 13);
      return;
    }
    _map.fitCamera(CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(points),
      // Room for the names under the pins at the edges.
      padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 60),
      maxZoom: 14,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(companiesProvider);
    final all = async.value ?? const <CompanyProfile>[];
    final cities = <String>{
      for (final c in all)
        if ((c.city ?? '').trim().isNotEmpty) c.city!.trim(),
    }.toList()
      ..sort();
    final shown = _city.isEmpty
        ? all
        : all.where((c) => (c.city ?? '').trim() == _city).toList();
    final onMap = [
      for (final c in shown)
        if (c.point != null) c
    ];
    final selected = all.where((c) => c.id == _selected).firstOrNull;

    // Once the map and the companies are both there: open on the company
    // from ?id=, or frame them all.
    if (!_usedQuery && _ready && all.isNotEmpty) {
      _usedQuery = true;
      final id = GoRouterState.of(context).uri.queryParameters['id'];
      final c = all.where((c) => c.id == id).firstOrNull;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (c != null) {
          _select(c);
        } else {
          _frame(onMap);
        }
      });
    }

    final map = _Map(
      controller: _map,
      companies: onMap,
      selected: selected,
      onReady: () => setState(() => _ready = true),
      onPin: _select,
      onEmptyTap: () => setState(() => _selected = null),
    );

    final filters = SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final city in ['', ...cities])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                key: Key('map-city-${city.isEmpty ? 'all' : city}'),
                label: Text(city.isEmpty
                    ? _t(context, 'All (${all.length})', 'الكل (${all.length})')
                    : cityName(city, arabic: _ar(context))),
                selected: _city == city,
                onSelected: (_) {
                  setState(() {
                    _city = city;
                    _selected = null;
                  });
                  _frame([
                    for (final c in all)
                      if (city.isEmpty || (c.city ?? '').trim() == city) c
                  ]);
                },
                selectedColor: SpPal.green,
                backgroundColor: SpPal.card,
                side: BorderSide(color: _city == city ? SpPal.green : kSpLine),
                showCheckmark: false,
                labelStyle: SpTypography.labelLg.copyWith(
                  color: _city == city ? Colors.white : SpPal.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );

    final list = [
      for (final c in shown)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _CompanyRow(
            company: c,
            selected: c.id == _selected,
            onTap: () => _select(c),
          ),
        ),
      if (shown.isEmpty && !async.isLoading)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _t(context, 'No companies here yet.', 'لا توجد شركات بعد.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        ),
    ];

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.home),
            icon: const Icon(Icons.arrow_back),
            color: SpPal.ink,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(context, 'Companies on the map', 'الشركات على الخريطة'),
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  _t(context, 'Find a nursery or a farm-supply shop near you',
                      'ابحث عن مشتل أو متجر مستلزمات زراعية بالقرب منك'),
                  style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 900;
        if (wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              filters,
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 380,
                        child: ListView(children: list),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(child: map),
                            if (selected != null)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 16,
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 520),
                                    child: _SelectedCard(company: selected),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            header,
            filters,
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(height: 380, child: map),
            ),
            if (selected != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _SelectedCard(company: selected),
              ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: list),
            ),
          ],
        );
      }),
    );
  }
}

class _Map extends StatelessWidget {
  const _Map({
    required this.controller,
    required this.companies,
    required this.selected,
    required this.onReady,
    required this.onPin,
    required this.onEmptyTap,
  });

  final MapController controller;
  final List<CompanyProfile> companies;
  final CompanyProfile? selected;
  final VoidCallback onReady;
  final ValueChanged<CompanyProfile> onPin;
  final VoidCallback onEmptyTap;

  @override
  Widget build(BuildContext context) {
    // The chosen company is drawn last, on top of the others.
    final ordered = [
      for (final c in companies)
        if (c.id != selected?.id) c,
      if (selected != null && selected!.point != null) selected!,
    ];
    return Container(
      decoration: spInkCard(radius: 18, shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: _westBank,
          initialZoom: 9,
          onMapReady: onReady,
          onTap: (_, __) => onEmptyTap(),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'app.smartplanet.smart_planet',
          ),
          MarkerLayer(
            markers: [
              for (final c in ordered)
                Marker(
                  key: Key('map-pin-${c.id}'),
                  point: c.point!,
                  width: 150,
                  height: 92,
                  alignment: Alignment.topCenter,
                  child: _Pin(
                    company: c,
                    selected: c.id == selected?.id,
                    onTap: () => onPin(c),
                  ),
                ),
            ],
          ),
          const Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                '© OpenStreetMap',
                style: TextStyle(fontSize: 9, color: SpPal.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A round logo with a point under it and the company's name.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.company,
    required this.selected,
    required this.onTap,
  });

  final CompanyProfile company;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 54.0 : 44.0;
    final ring = selected ? SpPal.red : SpPal.green;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: ring, width: 3),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 6,
                      offset: Offset(0, 2)),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: company.logo != null
                  ? spImage(company.logo!, fit: BoxFit.cover)
                  : Icon(Icons.storefront, color: ring, size: size * 0.5),
            ),
            CustomPaint(
              size: const Size(12, 7),
              painter: _Tip(ring),
            ),
            Container(
              margin: const EdgeInsets.only(top: 1),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected ? SpPal.red : SpPal.card,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: selected ? SpPal.red : kSpLine),
              ),
              child: Text(
                company.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: selected ? Colors.white : SpPal.ink,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tip extends CustomPainter {
  const _Tip(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Tip old) => old.color != color;
}

class _Logo extends StatelessWidget {
  const _Logo({required this.company, this.size = 52});

  final CompanyProfile company;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: kSpLine),
        ),
        clipBehavior: Clip.antiAlias,
        child: company.logo != null
            ? spImage(company.logo!, fit: BoxFit.cover)
            : Icon(Icons.storefront, color: SpPal.green, size: size * 0.5),
      );
}

String _place(BuildContext context, CompanyProfile c) {
  final city = (c.city ?? '').trim();
  final parts = [
    if (city.isNotEmpty) cityName(city, arabic: _ar(context)),
    if ((c.address ?? '').trim().isNotEmpty) c.address!.trim(),
  ];
  // The address usually starts with the city already.
  if (parts.length == 2 && parts[1].startsWith(parts[0])) parts.removeAt(0);
  return parts.join(' · ');
}

/// A company in the list next to the map.
class _CompanyRow extends StatelessWidget {
  const _CompanyRow({
    required this.company,
    required this.selected,
    required this.onTap,
  });

  final CompanyProfile company;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = company;
    final place = _place(context, c);
    return Material(
      color: selected ? SpPal.green.withValues(alpha: 0.08) : SpPal.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('map-row-${c.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? SpPal.green : kSpLine,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              _Logo(company: c),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (place.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              SpTypography.labelMd.copyWith(color: SpPal.muted),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      c.point == null
                          ? _t(context, 'No place on the map yet',
                              'لم يُحدَّد موقعه على الخريطة بعد')
                          : _t(context, '${c.products} products',
                              '${c.products} منتج'),
                      style: SpTypography.labelSm.copyWith(
                        color: c.point == null ? SpPal.amber : SpPal.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                c.point == null ? Icons.location_off_outlined : Icons.place,
                color: selected ? SpPal.red : SpPal.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chosen company over the map: logo, place, counts and "Visit page".
class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.company});

  final CompanyProfile company;

  @override
  Widget build(BuildContext context) {
    final c = company;
    final place = _place(context, c);
    return Material(
      color: SpPal.card,
      elevation: 6,
      shadowColor: const Color(0x44000000),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _Logo(company: c, size: 60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.name,
                    style: SpTypography.titleMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (place.isNotEmpty)
                    Text(
                      place,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  if (!c.exactPin)
                    Text(
                      _t(context, 'Shown in the middle of its city',
                          'موقع تقريبي: وسط المدينة'),
                      style: SpTypography.labelSm.copyWith(color: SpPal.amber),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    _t(context, '${c.products} products · ${c.posts} posts',
                        '${c.products} منتج · ${c.posts} منشور'),
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SpInkButton(
              key: Key('map-visit-${c.id}'),
              label: _t(context, 'Visit', 'زيارة الصفحة'),
              icon: Icons.storefront_outlined,
              onPressed: () => context.push(AppRoutes.company(c.id)),
            ),
          ],
        ),
      ),
    );
  }
}
