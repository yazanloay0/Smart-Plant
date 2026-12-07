import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

enum CompanyOfferStatus { pending, approved, rejected }

/// A discount a company asked for on one of its products, for some days.
/// It shows in the store once the admin approves it.
class CompanyOffer {
  const CompanyOffer({
    required this.id,
    required this.productId,
    required this.productName,
    required this.imageAsset,
    required this.price,
    required this.salePrice,
    required this.percent,
    required this.startsAt,
    required this.endsAt,
    required this.note,
    required this.status,
    required this.companyName,
    this.adminNote,
  });

  factory CompanyOffer.fromJson(Map<String, dynamic> j) => CompanyOffer(
        id: j['id'] as String,
        productId: j['productId'] as String,
        productName: StoreProduct.lang == 'en'
            ? (j['productNameEn'] as String? ?? j['productName'] as String)
            : j['productName'] as String,
        imageAsset: j['imageAsset'] as String,
        price: (j['price'] as num).toDouble(),
        salePrice: (j['salePrice'] as num).toDouble(),
        percent: (j['percent'] as num).toInt(),
        startsAt: DateTime.parse(j['startsAt'] as String),
        endsAt: DateTime.parse(j['endsAt'] as String),
        note: j['note'] as String? ?? '',
        status: CompanyOfferStatus.values.byName(j['status'] as String),
        companyName: (j['company'] as Map)['name'] as String,
        adminNote: j['adminNote'] as String?,
      );

  final String id;
  final String productId;
  final String productName;
  final String imageAsset;
  final double price;
  final double salePrice;
  final int percent;
  final DateTime startsAt;
  final DateTime endsAt;
  final String note;
  final CompanyOfferStatus status;
  final String companyName;
  final String? adminNote;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool get running =>
      status == CompanyOfferStatus.approved &&
      !_today.isBefore(startsAt) &&
      !_today.isAfter(endsAt);

  bool get over => _today.isAfter(endsAt);
}

Future<List<CompanyOffer>> _fetch(String path, String? token) async {
  if (token == null) return const [];
  final rows = await apiSend('GET', path, token: token) as List;
  return [
    for (final r in rows) CompanyOffer.fromJson(r as Map<String, dynamic>)
  ];
}

/// The signed-in company's offers.
final myCompanyOffersProvider = FutureProvider<List<CompanyOffer>>((ref) {
  final s = ref.watch(sessionProvider);
  if (s.role != SessionRole.vendor) return const <CompanyOffer>[];
  return _fetch('/product-offers/mine', s.token);
});

/// Admin: every company's offers, waiting ones first.
final adminCompanyOffersProvider = FutureProvider<List<CompanyOffer>>((ref) {
  final s = ref.watch(sessionProvider);
  if (s.role != SessionRole.admin) return const <CompanyOffer>[];
  return _fetch('/product-offers', s.token);
});

/// Admin: offers waiting for a decision (badge).
final pendingCompanyOffersCountProvider = Provider<int>((ref) =>
    (ref.watch(adminCompanyOffersProvider).value ?? const <CompanyOffer>[])
        .where((o) => o.status == CompanyOfferStatus.pending)
        .length);

String _errorText(BuildContext c, String code) => switch (code) {
      'overlap' => _t(c, 'This product already has an offer on these days.',
          'يوجد عرض على هذا المنتج في الأيام نفسها.'),
      'bad_percent' =>
        _t(c, 'The discount is 5% to 70%.', 'يجب أن يكون الخصم بين 5% و70%.'),
      'bad_dates' => _t(c, 'Check the days.', 'تحقق من التواريخ.'),
      'too_long' =>
        _t(c, 'An offer lasts 60 days at most.', 'الحد الأقصى لمدة العرض 60 يوماً.'),
      'not_live' => _t(c, 'The product must be live in the store first.',
          'يجب أن يكون المنتج منشوراً في المتجر أولاً.'),
      'company_pending' => _t(c, 'Your company is waiting for approval.',
          'شركتكم بانتظار موافقة الإدارة.'),
      _ => _t(c, 'Could not save. Try again.', 'تعذّر الحفظ، يرجى المحاولة مرة أخرى.'),
    };

String _range(BuildContext c, DateTime a, DateTime b) {
  final loc = MaterialLocalizations.of(c);
  return '${loc.formatShortMonthDay(a)} – ${loc.formatShortMonthDay(b)}';
}

// ───────────────────────── Company side ─────────────────────────

/// The company's offers page: ask for a new discount, and see each one
/// waiting, running, ended or turned down.
class VendorOffersSection extends ConsumerWidget {
  const VendorOffersSection({super.key, required this.products});

  /// The company's products (only live ones can get an offer).
  final List<StoreProduct> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myCompanyOffersProvider);
    final live = [
      for (final p in products)
        if (p.approved) p
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final form = _OfferForm(products: live);
        final list = async.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => Text(
            _t(context, 'Could not load your offers.', 'تعذّر تحميل عروضكم.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.red),
          ),
          data: (offers) => offers.isEmpty
              ? Text(
                  _t(
                      context,
                      'No offers yet. Ask for a discount on a product and it shows in the store once the admin approves it.',
                      'لا توجد عروض بعد. اطلب خصماً على منتج وسيظهر في المتجر بعد موافقة الإدارة.'),
                  style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                )
              : Column(
                  children: [
                    for (final o in offers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CompanyOfferCard(offer: o),
                      ),
                  ],
                ),
        );
        if (c.maxWidth >= 1000) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 420, child: form),
              const SizedBox(width: 20),
              Expanded(child: list),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [form, const SizedBox(height: 20), list],
        );
      },
    );
  }
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({required this.products});

  final List<StoreProduct> products;

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  String? _productId;
  int _percent = 15;
  late DateTimeRange _days;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    _days =
        DateTimeRange(start: today, end: today.add(const Duration(days: 6)));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDays() async {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
      initialDateRange: _days,
    );
    if (picked != null) setState(() => _days = picked);
  }

  Future<void> _submit(StoreProduct? product) async {
    if (product == null) {
      spSnack(context, _t(context, 'Pick a product.', 'اختر المنتج.'));
      return;
    }
    if (_days.end.difference(_days.start).inDays > 60) {
      spSnack(context, _errorText(context, 'too_long'));
      return;
    }
    setState(() => _busy = true);
    try {
      await apiSend('POST', '/product-offers',
          token: ref.read(sessionProvider).token,
          body: {
            'productId': product.id,
            'percent': _percent,
            'startsAt': _day(_days.start),
            'endsAt': _day(_days.end),
            'note': _note.text.trim(),
          });
      if (!mounted) return;
      _note.clear();
      ref.invalidate(myCompanyOffersProvider);
      spSnack(
          context,
          _t(context, 'Sent. It goes live once the admin approves it.',
              'تم إرسال العرض، وسيظهر في المتجر بعد موافقة الإدارة.'));
    } on ApiException catch (e) {
      if (mounted) spSnack(context, _errorText(context, e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = widget.products;
    StoreProduct? product;
    for (final p in products) {
      if (p.id == _productId) product = p;
    }
    product ??= products.isEmpty ? null : products.first;
    final base = product?.listPrice;
    final sale = base == null ? null : (base * (100 - _percent)).round() / 100;
    final days = _days.end.difference(_days.start).inDays + 1;

    Text label(String t) => Text(
          t,
          style: SpTypography.labelLg.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w900,
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kSpLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_outlined, color: SpPal.red),
              const SizedBox(width: 8),
              Text(
                _t(context, 'New offer', 'عرض جديد'),
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (products.isEmpty)
            Text(
              _t(
                  context,
                  'Once one of your products is live, you can put it on offer here.',
                  'عند نشر منتج لكم في المتجر، يمكنكم إنشاء عرض عليه من هنا.'),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            )
          else ...[
            label(_t(context, 'Product', 'المنتج')),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              key: const Key('offer-product'),
              initialValue: product?.id,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: SpPal.paper,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kSpLine),
                ),
              ),
              items: [
                for (final p in products)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text(
                      '${p.name} · ${formatPrice(p.listPrice)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _productId = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: label(_t(context, 'Discount', 'الخصم'))),
                Text(
                  ltr('$_percent%'),
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.red,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            Slider(
              key: const Key('offer-percent'),
              value: _percent.toDouble(),
              min: 5,
              max: 70,
              divisions: 13,
              activeColor: SpPal.red,
              label: '$_percent%',
              onChanged: (v) => setState(() => _percent = v.round()),
            ),
            if (base != null && sale != null)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: SpPal.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(
                      _t(context, 'Customers pay ', 'يدفع العميل '),
                      style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                    ),
                    Text(
                      formatPrice(sale),
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatPrice(base),
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            label(_t(context, 'Days', 'الأيام')),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              key: const Key('offer-days'),
              onPressed: _pickDays,
              icon: const Icon(Icons.date_range, color: SpPal.green),
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                side: const BorderSide(color: kSpLine),
                backgroundColor: SpPal.paper,
              ),
              label: Text(
                '${_range(context, _days.start, _days.end)}  ·  ${_t(context, '$days days', '$days يوم')}',
                style: SpTypography.labelLg.copyWith(color: SpPal.ink),
              ),
            ),
            const SizedBox(height: 16),
            SpInkField(
              controller: _note,
              label: _t(context, 'Note to the admin (optional)',
                  'ملاحظة للإدارة (اختياري)'),
              hint: _t(context, 'e.g. end of season', 'مثال: نهاية الموسم'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SpInkButton(
              key: const Key('offer-submit'),
              label: _t(context, 'Send for approval', 'إرسال للموافقة'),
              icon: Icons.send_outlined,
              expand: true,
              onPressed: _busy ? null : () => _submit(product),
            ),
          ],
        ],
      ),
    );
  }
}

/// One offer: product, discount, days and where it stands. The company
/// can withdraw it; the admin approves or turns it down.
class CompanyOfferCard extends ConsumerStatefulWidget {
  const CompanyOfferCard({super.key, required this.offer, this.admin = false});

  final CompanyOffer offer;
  final bool admin;

  @override
  ConsumerState<CompanyOfferCard> createState() => _CompanyOfferCardState();
}

class _CompanyOfferCardState extends ConsumerState<CompanyOfferCard> {
  bool _busy = false;

  Future<void> _run(
      Future<Object?> Function(String? token) call, String done) async {
    setState(() => _busy = true);
    try {
      await call(ref.read(sessionProvider).token);
      ref.invalidate(myCompanyOffersProvider);
      ref.invalidate(adminCompanyOffersProvider);
      // Prices in the store may have changed.
      ref.read(storeControllerProvider.notifier).load();
      if (mounted) spSnack(context, done);
    } on ApiException catch (e) {
      if (mounted) spSnack(context, _errorText(context, e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t(context, 'Turn down the offer', 'رفض العرض')),
        content: TextField(
          controller: note,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: _t(context, 'Why? (the company sees this)',
                'السبب (سيظهر للشركة)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t(context, 'Cancel', 'إلغاء')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SpPal.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t(context, 'Turn down', 'رفض')),
          ),
        ],
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (ok != true || !mounted) return;
    await _run(
      (t) => apiSend('PATCH', '/product-offers/${widget.offer.id}',
          token: t, body: {'status': 'rejected', 'adminNote': text}),
      _t(context, 'Turned down.', 'تم رفض العرض.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.offer;
    final (Color color, String label) = switch (o.status) {
      CompanyOfferStatus.pending => (
          SpPal.amber,
          _t(context, 'Waiting for approval', 'بانتظار الموافقة')
        ),
      CompanyOfferStatus.rejected => (
          SpPal.red,
          _t(context, 'Turned down', 'مرفوض')
        ),
      CompanyOfferStatus.approved when o.running => (
          SpPal.green,
          _t(context, 'Running now', 'نشط حالياً')
        ),
      CompanyOfferStatus.approved when o.over => (
          SpPal.muted,
          _t(context, 'Ended', 'منتهٍ')
        ),
      CompanyOfferStatus.approved => (
          const Color(0xFF1F3A63),
          _t(context, 'Approved, starts soon', 'تمت الموافقة، يبدأ قريباً')
        ),
    };
    final canWithdraw =
        !widget.admin && !o.over && o.status != CompanyOfferStatus.rejected;

    return Container(
      key: Key('company-offer-${o.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: o.status == CompanyOfferStatus.pending && widget.admin
              ? SpPal.amber
              : kSpLine,
          width:
              o.status == CompanyOfferStatus.pending && widget.admin ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: spImage(o.imageAsset, fit: BoxFit.cover),
                    ),
                  ),
                  PositionedDirectional(
                    top: -6,
                    start: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: SpPal.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ltr('-${o.percent}%'),
                        style: SpTypography.labelSm.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.admin)
                      Text(
                        o.companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Text(
                      o.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          formatPrice(o.salePrice),
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.green,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatPrice(o.price),
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.date_range,
                            size: 14, color: SpPal.muted),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            _range(context, o.startsAt, o.endsAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: SpTypography.labelSm.copyWith(
                    color: color,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          if (o.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '«${o.note}»',
              style: SpTypography.labelMd.copyWith(color: SpPal.ink),
            ),
          ],
          if (o.adminNote != null && o.adminNote!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${_t(context, 'Admin: ', 'الإدارة: ')}${o.adminNote}',
              style: SpTypography.labelMd.copyWith(color: SpPal.red),
            ),
          ],
          if (widget.admin && o.status == CompanyOfferStatus.pending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SpInkButton(
                    key: Key('offer-approve-${o.id}'),
                    label: _t(context, 'Approve', 'موافقة'),
                    icon: Icons.check,
                    expand: true,
                    onPressed: _busy
                        ? null
                        : () => _run(
                              (t) => apiSend('PATCH', '/product-offers/${o.id}',
                                  token: t, body: {'status': 'approved'}),
                              _t(
                                  context,
                                  'Approved. It shows in the store on its days.',
                                  'تمت الموافقة، وسيظهر في المتجر خلال أيامه.'),
                            ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SpInkButton(
                    key: Key('offer-reject-${o.id}'),
                    label: _t(context, 'Turn down', 'رفض'),
                    icon: Icons.close,
                    color: SpPal.card,
                    textColor: SpPal.red,
                    expand: true,
                    onPressed: _busy ? null : _reject,
                  ),
                ),
              ],
            ),
          ],
          if (canWithdraw)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: Key('offer-withdraw-${o.id}'),
                onPressed: _busy
                    ? null
                    : () => _run(
                          (t) => apiSend('DELETE', '/product-offers/${o.id}',
                              token: t),
                          o.running
                              ? _t(context, 'Offer stopped.', 'تم إيقاف العرض.')
                              : _t(context, 'Offer withdrawn.', 'تم سحب العرض.'),
                        ),
                icon: const Icon(Icons.stop_circle_outlined,
                    size: 18, color: SpPal.red),
                label: Text(
                  o.running
                      ? _t(context, 'Stop it', 'إيقاف العرض')
                      : _t(context, 'Withdraw', 'سحب الطلب'),
                  style: SpTypography.labelMd.copyWith(color: SpPal.red),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Admin side ─────────────────────────

/// Admin: offers companies asked for, waiting ones first, with approve and
/// turn down.
class AdminCompanyOffers extends ConsumerWidget {
  const AdminCompanyOffers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminCompanyOffersProvider);
    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Text(
        _t(context, 'Could not load the offers.', 'تعذّر تحميل العروض.'),
        style: SpTypography.bodyMd.copyWith(color: SpPal.red),
      ),
      data: (offers) => offers.isEmpty
          ? Text(
              _t(context, 'No company has asked for an offer yet.',
                  'لم تطلب أي شركة عرضاً بعد.'),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            )
          : LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 1000 ? 2 : 1;
                final w = (c.maxWidth - (cols - 1) * 12) / cols;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final o in offers)
                      SizedBox(
                        width: w,
                        child: CompanyOfferCard(offer: o, admin: true),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
