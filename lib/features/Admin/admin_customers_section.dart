import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart' show ltr;
import '../../core/widgets/sp_tatreez.dart';
import 'application/home_admin_controller.dart';
import '../../core/widgets/sp_motion.dart';

enum _Filter { all, buyers, blocked }

/// Admin → Customers: every real customer account, with how many orders
/// they made and how much they paid, search, and block / unblock.
class AdminCustomersSection extends ConsumerStatefulWidget {
  const AdminCustomersSection({super.key});

  @override
  ConsumerState<AdminCustomersSection> createState() =>
      _AdminCustomersSectionState();
}

class _AdminCustomersSectionState extends ConsumerState<AdminCustomersSection> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;
    final all = ref.watch(customersProvider);
    final controller = ref.read(customersProvider.notifier);

    final q = _search.text.trim().toLowerCase();
    final shown = [
      for (final c in all)
        if ((q.isEmpty ||
                c.name.toLowerCase().contains(q) ||
                c.email.toLowerCase().contains(q) ||
                c.phone.contains(q) ||
                cityName(c.city, arabic: ar).contains(q)) &&
            switch (_filter) {
              _Filter.all => true,
              _Filter.buyers => c.orders > 0,
              _Filter.blocked => !c.isActive,
            })
          c,
    ];
    final buyers = all.where((c) => c.orders > 0).length;
    final blocked = all.where((c) => !c.isActive).length;
    final spent = all.fold<double>(0, (s, c) => s + c.spent);

    Widget stat(String value, String label, IconData icon, Color color) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SpPal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kSpLine),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.titleMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    Widget chip(_Filter f, String label, int count) => ChoiceChip(
          selected: _filter == f,
          onSelected: (_) => setState(() => _filter = f),
          showCheckmark: false,
          label: Text('$label · $count'),
          selectedColor: SpPal.green,
          backgroundColor: SpPal.card,
          side: BorderSide(color: _filter == f ? SpPal.green : kSpLine),
          labelStyle: SpTypography.labelMd.copyWith(
            color: _filter == f ? Colors.white : SpPal.ink,
            fontWeight: FontWeight.w700,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final tiles = [
              stat('${all.length}', t('Customers', 'عميل مسجّل'),
                  Icons.people_alt_outlined, SpPal.green),
              const SizedBox(width: 10),
              stat('$buyers', t('Have ordered', 'طلبوا من المتجر'),
                  Icons.shopping_bag_outlined, SpPal.indigo),
              const SizedBox(width: 10),
              stat(
                  '₪${spent.toStringAsFixed(0)}',
                  t('Paid in all', 'مجموع المدفوع'),
                  Icons.payments_outlined,
                  SpPal.amber),
            ];
            return box.maxWidth < 520
                ? Column(
                    children: [
                      Row(children: tiles.sublist(0, 3)),
                      const SizedBox(height: 10),
                      Row(children: [tiles[4]]),
                    ],
                  )
                : Row(children: tiles);
          },
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('customers-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: t('Search by name, email, phone or city',
                'ابحث بالاسم أو البريد الإلكتروني أو الهاتف أو المدينة'),
            prefixIcon: const Icon(Icons.search, color: SpPal.muted),
            filled: true,
            fillColor: SpPal.card,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kSpLine),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kSpLine),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(_Filter.all, t('All', 'الكل'), all.length),
            chip(_Filter.buyers, t('Ordered', 'طلبوا'), buyers),
            chip(_Filter.blocked, t('Blocked', 'المحظورون'), blocked),
          ],
        ),
        const SizedBox(height: 14),
        if (all.isEmpty && controller.loading)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator(color: SpPal.green)),
          )
        else if (shown.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: SpPal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kSpLine),
            ),
            child: Column(
              children: [
                const Icon(Icons.person_search_outlined,
                    size: 36, color: SpPal.muted),
                const SizedBox(height: 8),
                Text(
                  all.isEmpty
                      ? t('No customers yet.', 'لا يوجد عملاء بعد.')
                      : t('No one matches.', 'لا توجد نتائج مطابقة للبحث.'),
                  style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          )
        else
          for (final c in shown)
            _CustomerCard(
              customer: c,
              ar: ar,
              onToggle: () => _confirmToggle(context, c, ar),
            ),
      ],
    );
  }

  Future<void> _confirmToggle(
      BuildContext context, AdminCustomer c, bool ar) async {
    String t(String en, String a) => ar ? a : en;
    final blocking = c.isActive;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: SpPal.card,
        title: Text(blocking
            ? t('Block ${c.name}?', 'هل تريد حظر ${c.name}؟')
            : t('Unblock ${c.name}?', 'هل تريد إلغاء حظر ${c.name}؟')),
        content: Text(blocking
            ? t("They won't be able to sign in until you unblock them.",
                'لن يتمكن من تسجيل الدخول إلى حسابه حتى يُلغى الحظر.')
            : t('They can sign in again.',
                'سيتمكن من تسجيل الدخول إلى حسابه مجدداً.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('Cancel', 'إلغاء')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              blocking ? t('Block', 'حظر') : t('Unblock', 'إلغاء الحظر'),
              style: TextStyle(
                color: blocking ? SpPal.red : SpPal.green,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(customersProvider.notifier).toggleActive(c.id);
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.customer,
    required this.ar,
    required this.onToggle,
  });

  final AdminCustomer customer;
  final bool ar;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    String t(String en, String a) => ar ? a : en;
    final initials = c.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.substring(0, 1).toUpperCase())
        .join();
    String date(DateTime? d) =>
        d == null ? '—' : '${d.day}/${d.month}/${d.year}';

    Widget fact(IconData icon, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: SpPal.muted),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ),
          ],
        );

    return SpPress(
        child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.isActive ? SpPal.card : SpPal.stone,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.isActive ? kSpLine : SpPal.red.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: c.isActive
                    ? [SpPal.green, const Color(0xFF4E8A5C)]
                    : [SpPal.muted, SpPal.muted],
              ),
            ),
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: SpTypography.labelLg.copyWith(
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
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      c.name,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (!c.isActive) _Tag(t('Blocked', 'محظور'), SpPal.red),
                    if (c.googleOnly) const _Tag('Google', SpPal.indigo),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    fact(Icons.mail_outline, c.email),
                    if (c.phone.isNotEmpty)
                      fact(Icons.phone_outlined, ltr(c.phone)),
                    if (c.city.isNotEmpty)
                      fact(Icons.location_city_outlined,
                          cityName(c.city, arabic: ar)),
                    fact(
                        Icons.event_outlined,
                        t('Joined ${date(c.joined)}',
                            'انضم في ${date(c.joined)}')),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Tag(
                      c.orders == 0
                          ? t('No orders yet', 'لم يطلب بعد')
                          : t('${c.orders} orders', '${c.orders} طلبات'),
                      c.orders == 0 ? SpPal.muted : SpPal.green,
                      icon: Icons.shopping_bag_outlined,
                    ),
                    if (c.spent > 0)
                      _Tag('₪${c.spent.toStringAsFixed(2)}', SpPal.amber,
                          icon: Icons.payments_outlined),
                    if (c.lastOrder != null)
                      _Tag(
                        t('Last order ${date(c.lastOrder)}',
                            'آخر طلب ${date(c.lastOrder)}'),
                        SpPal.indigo,
                        icon: Icons.history,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            key: Key('customer-block-${c.id}'),
            onPressed: onToggle,
            icon: Icon(
              c.isActive ? Icons.block : Icons.lock_open,
              size: 16,
              color: c.isActive ? SpPal.red : SpPal.green,
            ),
            label: Text(
              c.isActive ? t('Block', 'حظر') : t('Unblock', 'إلغاء الحظر'),
              style: SpTypography.labelMd.copyWith(
                color: c.isActive ? SpPal.red : SpPal.green,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color, {this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: SpTypography.labelSm.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
