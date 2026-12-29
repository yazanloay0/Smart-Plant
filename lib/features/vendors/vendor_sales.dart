import 'package:flutter/material.dart';

import '../../core/format/counts.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../orders/application/orders_controller.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

class VendorSalesChart extends StatefulWidget {
  const VendorSalesChart({
    super.key,
    required this.orders,
    required this.productIds,
  });

  /// Not cancelled, with at least one of the company's products.
  final List<Order> orders;
  final Set<String> productIds;

  @override
  State<VendorSalesChart> createState() => _VendorSalesChartState();
}

class _VendorSalesChartState extends State<VendorSalesChart> {
  int _days = 14;
  int? _hover;

  double _part(Order o) => o.items
      .where((i) => widget.productIds.contains(i.productId))
      .fold(0.0, (s, i) => s + i.total);

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = today.subtract(Duration(days: _days - 1));
    final before = first.subtract(Duration(days: _days));

    final perDay = List<double>.filled(_days, 0);
    final ordersPerDay = List<int>.filled(_days, 0);
    var previous = 0.0;
    for (final o in widget.orders) {
      final d = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day);
      final i = d.difference(first).inDays;
      final part = _part(o);
      if (i >= 0 && i < _days) {
        perDay[i] += part;
        ordersPerDay[i]++;
      } else if (!d.isBefore(before) && d.isBefore(first)) {
        previous += part;
      }
    }
    final total = perDay.fold(0.0, (s, v) => s + v);
    final count = ordersPerDay.fold(0, (s, v) => s + v);
    final top = perDay.fold(0.0, (m, v) => v > m ? v : m);
    final change = previous == 0 ? null : (total - previous) / previous * 100;
    final shown = _hover;

    Widget rangeChip(int d) {
      final selected = _days == d;
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 6),
        child: InkWell(
          key: Key('sales-range-$d'),
          onTap: () => setState(() {
            _days = d;
            _hover = null;
          }),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? SpPal.green : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected ? SpPal.green : kSpLine),
            ),
            child: Text(
              _t(context, '$d days', '$d يوم'),
              style: SpTypography.labelSm.copyWith(
                color: selected ? Colors.white : SpPal.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shown == null
                        ? formatPrice(total)
                        : formatPrice(perDay[shown]),
                    style: SpTypography.headlineMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shown == null
                        ? _t(
                            context,
                            '${enCount(count, 'order')} in $_days days',
                            '${count == 0 ? 'لا طلبات' : arOrders(count)} خلال آخر ${arDays(_days)}')
                        : '${loc.formatMediumDate(first.add(Duration(days: shown)))}'
                            ' · ${_t(context, enCount(ordersPerDay[shown], 'order'), ordersPerDay[shown] == 0 ? 'لا طلبات' : arOrders(ordersPerDay[shown]))}',
                    style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                  ),
                  if (shown == null && change != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          change >= 0 ? Icons.trending_up : Icons.trending_down,
                          size: 16,
                          color: change >= 0 ? SpPal.green : SpPal.red,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _t(
                              context,
                              '${change.abs().round()}% ${change >= 0 ? 'more' : 'less'} than the $_days days before',
                              '${change.abs().round()}% ${change >= 0 ? 'أكثر' : 'أقل'} مقارنةً بالـ$_days يوماً السابقة',
                            ),
                            style: SpTypography.labelSm.copyWith(
                              color: change >= 0 ? SpPal.green : SpPal.red,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            rangeChip(7),
            rangeChip(14),
            rangeChip(30),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: Directionality(
            // Time runs left to right, as in any chart.
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < _days; i++)
                  Expanded(
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _hover = i),
                      onExit: (_) => setState(() => _hover = null),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            setState(() => _hover = _hover == i ? null : i),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: _days > 20 ? 1.5 : 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: top == 0
                                    ? 3
                                    : (perDay[i] / top * 140).clamp(3, 140),
                                decoration: BoxDecoration(
                                  color: perDay[i] == 0
                                      ? kSpLine
                                      : (_hover == i
                                          ? SpPal.amber
                                          : SpPal.green),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 14,
                                child: (_days <= 14 ||
                                        i % 5 == 0 ||
                                        i == _days - 1)
                                    ? Text(
                                        '${first.add(Duration(days: i)).day}',
                                        style: SpTypography.labelSm.copyWith(
                                          color: SpPal.muted,
                                          fontSize: 10,
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (total == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _t(context, 'No sales in these days yet.',
                  'لا توجد مبيعات خلال هذه الفترة بعد.'),
              textAlign: TextAlign.center,
              style: SpTypography.labelMd.copyWith(color: SpPal.muted),
            ),
          ),
      ],
    );
  }
}

/// The company's best sellers: units sold and money, with a bar each.
class VendorTopProducts extends StatelessWidget {
  const VendorTopProducts({
    super.key,
    required this.orders,
    required this.products,
  });

  final List<Order> orders;
  final List<StoreProduct> products;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final p in products) p.id: p};
    final units = <String, int>{};
    final money = <String, double>{};
    final names = <String, String>{};
    final images = <String, String>{};
    for (final o in orders) {
      for (final i in o.items) {
        if (!byId.containsKey(i.productId) || i.unavailable) continue;
        units[i.productId] = (units[i.productId] ?? 0) + i.quantity;
        money[i.productId] = (money[i.productId] ?? 0) + i.total;
        names[i.productId] = byId[i.productId]!.name;
        images[i.productId] = byId[i.productId]!.imageAsset;
      }
    }
    final ids = units.keys.toList()
      ..sort((a, b) => units[b]!.compareTo(units[a]!));
    if (ids.isEmpty) {
      return Text(
        _t(context, 'Your best sellers show here once orders come in.',
            'ستظهر هنا منتجاتكم الأكثر مبيعاً عند تسليم الطلبات.'),
        style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
      );
    }
    final most = units[ids.first]!;
    return Column(
      children: [
        for (final (rank, id) in ids.take(5).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '${rank + 1}',
                    style: SpTypography.labelLg.copyWith(
                      color: rank == 0 ? SpPal.amber : SpPal.muted,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: spImage(images[id]!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              names[id]!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            _t(context, '${units[id]} sold · ',
                                'تم بيع ${units[id]} · '),
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                          Text(
                            formatPrice(money[id]!),
                            style: SpTypography.labelMd.copyWith(
                              color: SpPal.green,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: units[id]! / most,
                          minHeight: 6,
                          backgroundColor: kSpLine,
                          color: rank == 0 ? SpPal.amber : SpPal.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
