import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/orders_controller.dart';
import '../orders/orders_screen.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// Where an order is, for the company: what it has to do next.
enum VendorOrderStage { toPack, ready, onTheWay, delivered }

VendorOrderStage vendorStage(Order o, String company) {
  if (o.status == OrderStatus.delivered) return VendorOrderStage.delivered;
  if (o.status == OrderStatus.shipped) return VendorOrderStage.onTheWay;
  final mine = o.companies.where((c) => c.name == company);
  return mine.isNotEmpty && mine.first.ready
      ? VendorOrderStage.ready
      : VendorOrderStage.toPack;
}

/// The company's orders: filter by stage, and "ready" once its part is
/// packed, so the admin and the courier know they can collect it.
class VendorOrdersSection extends ConsumerStatefulWidget {
  const VendorOrdersSection({
    super.key,
    required this.orders,
    required this.productIds,
    required this.company,
  });

  /// Not cancelled, and with at least one of this company's products.
  final List<Order> orders;
  final Set<String> productIds;

  /// The company's name (unique), as orders list it.
  final String company;

  @override
  ConsumerState<VendorOrdersSection> createState() =>
      _VendorOrdersSectionState();
}

class _VendorOrdersSectionState extends ConsumerState<VendorOrdersSection> {
  VendorOrderStage? _stage = VendorOrderStage.toPack;

  String _label(BuildContext c, VendorOrderStage? s) => switch (s) {
        null => _t(c, 'All', 'الكل'),
        VendorOrderStage.toPack => _t(c, 'To pack', 'بانتظار التجهيز'),
        VendorOrderStage.ready => _t(c, 'Ready', 'جاهزة للاستلام'),
        VendorOrderStage.onTheWay => _t(c, 'On the way', 'بالطريق'),
        VendorOrderStage.delivered => _t(c, 'Delivered', 'تم التوصيل'),
      };

  @override
  Widget build(BuildContext context) {
    final counts = <VendorOrderStage, int>{};
    for (final o in widget.orders) {
      final s = vendorStage(o, widget.company);
      counts[s] = (counts[s] ?? 0) + 1;
    }
    final shown = [
      for (final o in widget.orders)
        if (_stage == null || vendorStage(o, widget.company) == _stage) o,
    ];

    Widget chip(VendorOrderStage? s) {
      final selected = _stage == s;
      final n = s == null ? widget.orders.length : (counts[s] ?? 0);
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          key: Key('vendor-orders-${s?.name ?? 'all'}'),
          selected: selected,
          onSelected: (_) => setState(() => _stage = s),
          showCheckmark: false,
          selectedColor: SpPal.green,
          backgroundColor: SpPal.card,
          side: BorderSide(color: selected ? SpPal.green : kSpLine),
          label: Text(
            '${_label(context, s)} · $n',
            style: SpTypography.labelMd.copyWith(
              color: selected ? Colors.white : SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip(VendorOrderStage.toPack),
              chip(VendorOrderStage.ready),
              chip(VendorOrderStage.onTheWay),
              chip(VendorOrderStage.delivered),
              chip(null),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _stage == VendorOrderStage.toPack
                  ? _t(context, 'Nothing to pack now.',
                      'لا توجد طلبات بانتظار التجهيز حالياً.')
                  : _t(context, 'No orders here.', 'لا توجد طلبات.'),
              textAlign: TextAlign.center,
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 1100 ? 2 : 1;
              final w = (c.maxWidth - (cols - 1) * 12) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final o in shown)
                    SizedBox(
                      width: w,
                      child: VendorOrderCard(
                        order: o,
                        productIds: widget.productIds,
                        company: widget.company,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

/// One order as the company sees it: its own items and money, where the
/// order is, and the "ready" button while it is being prepared.
class VendorOrderCard extends ConsumerStatefulWidget {
  const VendorOrderCard({
    super.key,
    required this.order,
    required this.productIds,
    required this.company,
  });

  final Order order;
  final Set<String> productIds;
  final String company;

  @override
  ConsumerState<VendorOrderCard> createState() => _VendorOrderCardState();
}

class _VendorOrderCardState extends ConsumerState<VendorOrderCard> {
  bool _busy = false;

  /// "We don't have this": asks why (optional), then takes the line off
  /// the bill; the customer and the admin are told.
  Future<void> _unavailable(OrderItem item) async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: SpPal.paper,
        title: Text(_t(c, 'Not available?', 'المنتج غير متوفر؟')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _t(
                c,
                '${item.fullName} ×${item.quantity} leaves the bill. '
                    'The customer and the admin will be told.',
                'سيُحذف ${item.fullName} ×${item.quantity} من الفاتورة '
                    'ولن يُحتسب على العميل، وسيتم إبلاغه وإبلاغ الإدارة.',
              ),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: _t(c, 'Why? (optional) e.g. sold out',
                    'السبب (اختياري)، مثال: نفد من المخزون'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(_t(c, 'Back', 'رجوع')),
          ),
          FilledButton(
            key: const Key('vendor-unavailable-confirm'),
            style: FilledButton.styleFrom(backgroundColor: SpPal.red),
            onPressed: () => Navigator.pop(c, true),
            child: Text(_t(c, 'Not available', 'غير متوفر')),
          ),
        ],
      ),
    );
    final text = note.text;
    // The dialog is still closing: let its field go first.
    Future.delayed(const Duration(seconds: 1), note.dispose);
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final error = await ref
        .read(ordersProvider.notifier)
        .markUnavailable(widget.order.id, item, text);
    if (!mounted) return;
    setState(() => _busy = false);
    spSnack(
      context,
      error == null
          ? _t(context, 'Done. The customer was told.',
              'تم حذفه من الطلب وإبلاغ العميل.')
          : error == 'too_late'
              ? _t(context, 'The order has already left.', 'تم شحن الطلب.')
              : _t(context, 'Could not save. Try again.',
                  'تعذّر الحفظ، يرجى المحاولة مرة أخرى.'),
    );
  }

  Future<void> _setReady(bool ready) async {
    setState(() => _busy = true);
    final error = await ref
        .read(ordersProvider.notifier)
        .markReady(widget.order.id, ready);
    if (!mounted) return;
    setState(() => _busy = false);
    spSnack(
      context,
      error == null
          ? (ready
              ? _t(context, 'Marked ready. The courier can collect it.',
                  'الطلب جاهز ويمكن لمندوب التوصيل استلامه.')
              : _t(context, 'Back to preparing.', 'أُعيد إلى قيد التجهيز.'))
          : error == 'too_late'
              ? _t(context, 'The order has already left.', 'تم شحن الطلب.')
              : _t(context, 'Could not save. Try again.',
                  'تعذّر الحفظ، يرجى المحاولة مرة أخرى.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loc = MaterialLocalizations.of(context);
    final o = widget.order;
    final mine = [
      for (final i in o.items)
        if (widget.productIds.contains(i.productId)) i
    ];
    final part = mine.fold(0.0, (s, i) => s + i.total);
    final others = o.companies.where((c) => c.name != widget.company).length;
    final stage = vendorStage(o, widget.company);
    final stageColor = switch (stage) {
      VendorOrderStage.toPack => SpPal.amber,
      VendorOrderStage.ready => SpPal.green,
      VendorOrderStage.onTheWay => const Color(0xFF1F3A63),
      VendorOrderStage.delivered => SpPal.muted,
    };
    final stageLabel = switch (stage) {
      VendorOrderStage.toPack => _t(context, 'To pack', 'بانتظار التجهيز'),
      VendorOrderStage.ready =>
        _t(context, 'Ready for pick-up', 'جاهزة للاستلام'),
      VendorOrderStage.onTheWay => orderStatusLabel(l10n, o.status),
      VendorOrderStage.delivered => orderStatusLabel(l10n, o.status),
    };

    return Container(
      key: Key('vendor-order-${o.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kSpLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                ltr(o.id),
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${loc.formatShortDate(o.createdAt)} · ${o.address.city}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: stageColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 9, color: stageColor),
                    const SizedBox(width: 5),
                    Text(
                      stageLabel,
                      style: SpTypography.labelSm.copyWith(
                        color: stageColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final i in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 38,
                      height: 38,
                      child: spImage(i.imageAsset, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelLg.copyWith(
                            color: i.unavailable ? SpPal.muted : SpPal.ink,
                            fontWeight: FontWeight.w700,
                            decoration: i.unavailable
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (i.unavailable)
                          Text(
                            _t(context, 'Not available', 'غير متوفر') +
                                (i.unavailableNote == null
                                    ? ''
                                    : ' · ${i.unavailableNote}'),
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.red,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!i.unavailable &&
                      o.status == OrderStatus.processing &&
                      i.id != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: TextButton.icon(
                        key: Key('vendor-unavailable-${i.id}'),
                        onPressed: _busy ? null : () => _unavailable(i),
                        style: TextButton.styleFrom(
                          foregroundColor: SpPal.red,
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.remove_shopping_cart_outlined,
                            size: 16),
                        label: Text(_t(context, 'Not available', 'غير متوفر')),
                      ),
                    ),
                  Text(
                    '×${i.quantity}',
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 70,
                    child: Text(
                      formatPrice(i.total),
                      textAlign: TextAlign.end,
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 18, color: kSpLine),
          Row(
            children: [
              Expanded(
                child: Text(
                  others > 0
                      ? _t(context, '+ items from $others other companies',
                          '+ منتجات من $others شركات أخرى في الطلب نفسه')
                      : _t(context, 'Only your products', 'الطلب بالكامل من منتجاتكم'),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ),
              Text(
                _t(context, 'Your part ', 'حصتكم '),
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
              Text(
                formatPrice(part),
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.green,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (o.status == OrderStatus.processing) ...[
            const SizedBox(height: 12),
            if (stage == VendorOrderStage.toPack)
              SpInkButton(
                key: Key('vendor-ready-${o.id}'),
                label: _t(context, 'Packed, ready for pick-up',
                    'تم التجهيز، جاهز للاستلام'),
                icon: Icons.inventory_2_outlined,
                expand: true,
                onPressed: _busy ? null : () => _setReady(true),
              )
            else
              Row(
                children: [
                  const Icon(Icons.check_circle, color: SpPal.green, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _t(context, 'Waiting for the courier to collect it.',
                          'بانتظار وصول مندوب التوصيل لاستلامه.'),
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    key: Key('vendor-unready-${o.id}'),
                    onPressed: _busy ? null : () => _setReady(false),
                    child: Text(
                      _t(context, 'Not yet', 'غير جاهز بعد'),
                      style: SpTypography.labelMd.copyWith(color: SpPal.red),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

/// For the admin and the courier: which companies have packed their part
/// ("Ready 1/2 · Khilfeh ✓"). Nothing for orders that already left.
class OrderReadyLine extends StatelessWidget {
  const OrderReadyLine({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    if (o.status != OrderStatus.processing || o.companies.isEmpty) {
      return const SizedBox.shrink();
    }
    final done = o.companies.where((c) => c.ready).length;
    final all = done == o.companies.length;
    final color = all ? SpPal.green : SpPal.amber;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(all ? Icons.check_circle : Icons.hourglass_bottom,
              size: 14, color: color),
          Text(
            all
                ? _t(context, 'Packed, ready for pick-up',
                    'جهّزت جميع الشركات طلباتها، جاهز للاستلام')
                : _t(context, 'Packed $done of ${o.companies.length}',
                    'جهّزت $done من ${o.companies.length} شركات'),
            style: SpTypography.labelSm.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!all)
            for (final c in o.companies)
              Text(
                '${c.ready ? '✓' : '…'} ${c.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: c.ready ? SpPal.green : SpPal.muted,
                ),
              ),
        ],
      ),
    );
  }
}
