import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../orders/application/coupons.dart';
import '../store/application/store_controller.dart';

/// One offer as the admin sees it: upcoming, running or ended, and how
/// many orders used it.
class AdminOffer {
  const AdminOffer({
    required this.code,
    required this.titleEn,
    required this.titleAr,
    required this.starts,
    required this.expires,
    this.percent,
    this.amount,
    this.minSubtotal = 0,
    this.firstOrderOnly = false,
    this.used = 0,
  });

  final String code;
  final String titleEn;
  final String titleAr;
  final int? percent;
  final double? amount;
  final double minSubtotal;

  /// First and last day it works.
  final DateTime starts;
  final DateTime expires;
  final bool firstOrderOnly;
  final int used;

  bool get ended => expires.isBefore(DateUtils.dateOnly(DateTime.now()));
  bool get upcoming => starts.isAfter(DateUtils.dateOnly(DateTime.now()));

  /// Not over yet (running now or starting later).
  bool get running => !ended;

  String get discountLabel =>
      percent != null ? '$percent%' : formatPrice(amount!);

  factory AdminOffer.fromJson(Map<String, dynamic> j) => AdminOffer(
        code: j['code'] as String,
        titleEn: j['titleEn'] as String,
        titleAr: j['titleAr'] as String,
        percent: (j['percent'] as num?)?.toInt(),
        amount: (j['amount'] as num?)?.toDouble(),
        minSubtotal: (j['minSubtotal'] as num?)?.toDouble() ?? 0,
        firstOrderOnly: j['firstOrderOnly'] == true,
        starts:
            DateTime.parse((j['starts'] as String?) ?? j['expires'] as String),
        expires: DateTime.parse(j['expires'] as String),
        used: (j['used'] as num?)?.toInt() ?? 0,
      );
}

String _day(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// All offers for the admin (GET /coupons?all=1), with add, edit and end.
/// Every change also refreshes the customers' list of offers.
class AdminOffersController extends AsyncNotifier<List<AdminOffer>> {
  String? get _token => ref.read(sessionProvider).token;

  @override
  Future<List<AdminOffer>> build() async {
    final token = ref.watch(sessionProvider).token;
    final rows = await apiSend('GET', '/coupons?all=1', token: token) as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>()) AdminOffer.fromJson(r)
    ];
  }

  Future<void> _refresh() async {
    ref.invalidateSelf();
    await ref.read(couponsProvider.notifier).load();
  }

  /// Returns an error code, or null when saved.
  Future<String?> save(Map<String, Object?> body, {String? code}) async {
    try {
      await apiSend(
        code == null ? 'POST' : 'PATCH',
        code == null ? '/coupons' : '/coupons/$code',
        token: _token,
        body: body,
      );
      await _refresh();
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  /// Removes it, or ends it today when orders already used it.
  Future<String?> remove(String code) async {
    try {
      await apiSend('DELETE', '/coupons/$code', token: _token);
      await _refresh();
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }
}

final adminOffersProvider =
    AsyncNotifierProvider<AdminOffersController, List<AdminOffer>>(
        AdminOffersController.new);

String _errorText(bool ar, String code) => switch (code) {
      'bad_code' => ar
          ? 'يجب أن يتكون الرمز من 3 إلى 20 حرفاً إنجليزياً أو رقماً.'
          : 'The code is 3 to 20 English letters or numbers.',
      'code_taken' => ar ? 'هذا الرمز مستخدم مسبقاً.' : 'This code already exists.',
      'need_title' => ar ? 'أدخل وصف العرض.' : 'Write what the offer is.',
      'bad_discount' =>
        ar ? 'اختر نسبة أو مبلغاً.' : 'Choose a percentage or an amount.',
      'bad_percent' => ar ? 'يجب أن تكون النسبة بين 1 و90.' : 'The percentage is 1 to 90.',
      'bad_amount' => ar ? 'يجب أن يكون المبلغ أكبر من صفر.' : 'Enter an amount.',
      'bad_date' => ar ? 'اختر تاريخ انتهاء العرض.' : 'Choose the last day.',
      'bad_start' => ar ? 'اختر تاريخ بدء العرض.' : 'Choose the first day.',
      'bad_range' =>
        ar ? 'تاريخ الانتهاء يسبق تاريخ البدء.' : 'The offer ends before it starts.',
      'network' => ar ? 'الخادم غير متاح حالياً.' : 'The server is not running.',
      _ => ar ? 'تعذّر تنفيذ العملية، يرجى المحاولة مرة أخرى.' : 'That did not work, try again.',
    };

/// The "Offers" page of the admin panel.
class AdminOffersSection extends ConsumerWidget {
  const AdminOffersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final async = ref.watch(adminOffersProvider);

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(color: SpPal.green)),
      ),
      error: (e, _) => SpEmptyState(
        icon: Icons.cloud_off_outlined,
        title: ar ? 'تعذّر تحميل العروض' : "Couldn't load the offers",
        body: _errorText(ar, e is ApiException ? e.code : ''),
      ),
      data: (offers) {
        final running = [
          for (final o in offers)
            if (o.running) o,
        ];
        final ended = [
          for (final o in offers)
            if (!o.running) o,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ar
                  ? 'تظهر العروض للعملاء في الصفحة الرئيسية والمتجر، وتُطبَّق تلقائياً '
                      'على السلة عند بلوغ الحد الأدنى (أفضل عرض فقط، دون رمز).'
                  : 'Offers show on the customers\' home and store pages and '
                      'apply on their own once a cart reaches the minimum (the '
                      'best one only, no code).',
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
            const SizedBox(height: 16),
            if (offers.isEmpty)
              SpEmptyState(
                icon: Icons.local_offer_outlined,
                title: ar ? 'لا توجد عروض' : 'No offers yet',
                body: ar
                    ? 'اضغط «عرض جديد» لإنشاء أول عرض.'
                    : 'Tap "New offer" to add the first one.',
              ),
            for (final o in running)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OfferRow(offer: o),
              ),
            if (ended.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                ar ? 'عروض منتهية' : 'Ended',
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.muted,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final o in ended)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OfferRow(offer: o),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _OfferRow extends ConsumerWidget {
  const _OfferRow({required this.offer});

  final AdminOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final o = offer;
    final color = o.running ? SpPal.red : SpPal.muted;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(color: o.running ? SpPal.card : SpPal.paper),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              o.discountLabel,
              style: SpTypography.titleMd.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    SpInkChip(
                      icon: Icons.circle,
                      iconColor: o.ended
                          ? SpPal.muted
                          : o.upcoming
                              ? SpPal.amber
                              : SpPal.green,
                      label: o.ended
                          ? (ar ? 'منتهٍ' : 'Ended')
                          : o.upcoming
                              ? (ar ? 'لم يبدأ بعد' : 'Upcoming')
                              : (ar ? 'نشط' : 'Running'),
                    ),
                    if (o.firstOrderOnly)
                      SpInkChip(label: ar ? 'لأول طلب' : 'First order'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ar ? o.titleAr : o.titleEn,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  [
                    '${_day(o.starts)} → ${_day(o.expires)}',
                    if (o.minSubtotal > 0)
                      ar
                          ? 'للطلبات التي تزيد على ${formatPrice(o.minSubtotal)}'
                          : 'over ${formatPrice(o.minSubtotal)}',
                    ar ? 'استُخدم ${o.used} مرة' : 'used ${o.used}×',
                  ].join(' · '),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('offer-edit-${o.code}'),
            tooltip: ar ? 'تعديل' : 'Edit',
            onPressed: () => showOfferForm(context, ref, offer: o),
            icon: const Icon(Icons.edit_outlined, color: SpPal.green),
          ),
          if (o.running)
            IconButton(
              key: Key('offer-end-${o.code}'),
              tooltip: ar ? 'إنهاء' : 'End',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    backgroundColor: SpPal.paper,
                    title:
                        Text(ar ? 'هل تريد إنهاء العرض ${o.code}؟' : 'End ${o.code}?'),
                    content: Text(
                      o.used > 0
                          ? (ar
                              ? 'استُخدم هذا العرض في طلبات سابقة، لذلك سيتوقف اعتباراً من اليوم ويبقى في السجل.'
                              : 'Orders used it, so it stops today and stays in the history.')
                          : (ar
                              ? 'لم يُستخدم هذا العرض، لذلك سيُحذف.'
                              : 'Nobody used it, so it will be removed.'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d, false),
                        child: Text(ar ? 'لا' : 'No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(d, true),
                        style: TextButton.styleFrom(foregroundColor: SpPal.red),
                        child: Text(ar ? 'إنهاء' : 'End it'),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                final error =
                    await ref.read(adminOffersProvider.notifier).remove(o.code);
                if (context.mounted) {
                  spSnack(
                    context,
                    error == null
                        ? (ar ? 'تم إنهاء العرض.' : 'Offer ended.')
                        : _errorText(ar, error),
                  );
                }
              },
              icon: const Icon(Icons.block, color: SpPal.red),
            ),
        ],
      ),
    );
  }
}

/// Add or edit an offer.
Future<void> showOfferForm(
  BuildContext context,
  WidgetRef ref, {
  AdminOffer? offer,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _OfferForm(offer: offer),
  );
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({this.offer});

  final AdminOffer? offer;

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  late final _titleAr =
      TextEditingController(text: widget.offer?.titleAr ?? '');
  late final _titleEn =
      TextEditingController(text: widget.offer?.titleEn ?? '');
  late final _value = TextEditingController(
    text: widget.offer == null
        ? ''
        : widget.offer!.percent?.toString() ??
            widget.offer!.amount!.toStringAsFixed(0),
  );
  late final _min = TextEditingController(
    text: widget.offer == null || widget.offer!.minSubtotal == 0
        ? ''
        : widget.offer!.minSubtotal.toStringAsFixed(0),
  );
  late bool _isPercent = widget.offer?.amount == null;
  late bool _firstOrder = widget.offer?.firstOrderOnly ?? false;
  late DateTime _starts =
      widget.offer?.starts ?? DateUtils.dateOnly(DateTime.now());
  late DateTime _expires = widget.offer?.expires ??
      DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 30));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_titleAr, _titleEn, _value, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String en, String ar) => _ar ? ar : en;

  Future<void> _save() async {
    final value = num.tryParse(_value.text.trim());
    if (value == null) {
      setState(() => _error = _t('Enter the discount.', 'أدخل قيمة الخصم.'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await ref.read(adminOffersProvider.notifier).save(
      {
        'titleAr': _titleAr.text.trim(),
        'titleEn': _titleEn.text.trim(),
        'percent': _isPercent ? value.round() : null,
        'amount': _isPercent ? null : value,
        'minSubtotal': num.tryParse(_min.text.trim()) ?? 0,
        'starts': _day(_starts),
        'expires': _day(_expires),
        'firstOrderOnly': _firstOrder,
      },
      code: widget.offer?.code,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = _errorText(_ar, error);
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(content: Text(_t('Offer saved.', 'تم حفظ العرض.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.offer != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing
                  ? _t('Edit offer', 'تعديل العرض')
                  : _t('New offer', 'عرض جديد'),
              style: SpTypography.titleMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            const SpTatreezBand.subtle(),
            const SizedBox(height: 14),
            SpInkField(
              key: const Key('offer-title-ar'),
              controller: _titleAr,
              label: _t('What is it (Arabic)', 'وصف العرض (بالعربية)'),
              hint: 'خصم 20% على نباتات الربيع',
              icon: Icons.text_fields,
            ),
            const SizedBox(height: 10),
            SpInkField(
              key: const Key('offer-title-en'),
              controller: _titleEn,
              label: _t('What is it (English)', 'وصف العرض (بالإنجليزية)'),
              hint: '20% off spring plants',
              icon: Icons.text_fields,
            ),
            const SizedBox(height: 14),
            Text(
              _t('Discount', 'الخصم'),
              style: SpTypography.labelLg.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: Text(_t('Percentage %', 'نسبة %')),
                  selected: _isPercent,
                  onSelected: (_) => setState(() => _isPercent = true),
                  selectedColor: SpPal.green.withValues(alpha: 0.18),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(_t('Amount ₪', 'مبلغ ₪')),
                  selected: !_isPercent,
                  onSelected: (_) => setState(() => _isPercent = false),
                  selectedColor: SpPal.green.withValues(alpha: 0.18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SpInkField(
                    key: const Key('offer-value'),
                    controller: _value,
                    label: _isPercent
                        ? _t('Percent', 'النسبة')
                        : _t('Amount', 'المبلغ'),
                    hint: _isPercent ? '10' : '5',
                    icon: _isPercent ? Icons.percent : Icons.attach_money,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SpInkField(
                    key: const Key('offer-min'),
                    controller: _min,
                    label: _t('Min. order ₪', 'الحد الأدنى للطلب ₪'),
                    hint: '0',
                    icon: Icons.shopping_cart_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _DateBox(
                    key: const Key('offer-start'),
                    label: _t('First day', 'تاريخ البدء'),
                    value: _starts,
                    onPick: (d) => setState(() {
                      _starts = d;
                      if (_expires.isBefore(d)) _expires = d;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DateBox(
                    key: const Key('offer-date'),
                    label: _t('Last day', 'تاريخ الانتهاء'),
                    value: _expires,
                    first: _starts,
                    onPick: (d) => setState(() => _expires = d),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              key: const Key('offer-first-order'),
              contentPadding: EdgeInsets.zero,
              value: _firstOrder,
              onChanged: (v) => setState(() => _firstOrder = v),
              activeThumbColor: Colors.white,
              activeTrackColor: SpPal.green,
              title: Text(
                _t('First order only', 'للطلب الأول فقط'),
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                _t('A welcome offer for new customers.',
                    'عرض ترحيبي للعملاء الجدد.'),
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: SpTypography.bodyMd.copyWith(color: SpPal.red),
              ),
            ],
            const SizedBox(height: 18),
            SpInkButton(
              key: const Key('offer-save'),
              label: _saving
                  ? _t('Saving…', 'جارٍ الحفظ…')
                  : _t('Save offer', 'حفظ العرض'),
              icon: Icons.check,
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// A tappable day, for the offer form.
class _DateBox extends StatelessWidget {
  const _DateBox({
    super.key,
    required this.label,
    required this.value,
    required this.onPick,
    this.first,
  });

  final String label;
  final DateTime value;
  final DateTime? first;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final today = DateUtils.dateOnly(DateTime.now());
        final min = first ?? today.subtract(const Duration(days: 365));
        final picked = await showDatePicker(
          context: context,
          initialDate: value.isBefore(min) ? min : value,
          firstDate: min,
          lastDate: today.add(const Duration(days: 730)),
        );
        if (picked != null) onPick(picked);
      },
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: spInkCard(),
        child: Row(
          children: [
            const Icon(Icons.event_outlined, color: SpPal.green, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
                  Text(
                    _day(value),
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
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
