import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../shell/quick_panels.dart';
import '../../../shell/application/shell_tab_provider.dart';
import '../../../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// "Why SmartPlant?": what you get with us, each in a soft circle with an
/// icon, a title and one line. Some open the matching page.
class HomeWhyUs extends ConsumerWidget {
  const HomeWhyUs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = ref.read(shellTabProvider.notifier);
    final items = [
      (
        icon: Icons.payments_outlined,
        title: _t(context, 'Pay on delivery', 'الدفع عند الاستلام'),
        sub: _t(context, 'Cash or card', 'نقداً أو بالبطاقة'),
        onTap: null as VoidCallback?,
      ),
      (
        icon: Icons.local_shipping_outlined,
        title: _t(context, 'Delivery to your door', 'توصيل حتى باب المنزل'),
        sub: _t(context, 'To every West Bank city', 'لجميع مدن الضفة الغربية'),
        onTap: null as VoidCallback?,
      ),
      (
        icon: Icons.redeem_outlined,
        title: _t(context, 'Free delivery', 'توصيل مجاني'),
        sub: _t(
          context,
          'On orders over ${formatPrice(kFreeDeliveryFrom)}',
          'للطلبات التي تزيد على ${formatPrice(kFreeDeliveryFrom)}',
        ),
        onTap: null as VoidCallback?,
      ),
      (
        icon: Icons.local_offer_outlined,
        title: _t(context, 'Offers without codes', 'عروض دون رموز'),
        sub: _t(context, 'The discount applies itself', 'يُطبَّق الخصم تلقائياً'),
        onTap: (() => showOffers(context)) as VoidCallback?,
      ),
      (
        icon: Icons.document_scanner_outlined,
        title: _t(context, 'Smart plant doctor', 'طبيب نباتات ذكي'),
        sub: _t(context, 'Snap a leaf, know what it has',
            'صوّر الورقة واعرف مشكلتها'),
        onTap: (() => tabs.go(ShellTab.doctor)) as VoidCallback?,
      ),
      (
        icon: Icons.support_agent_outlined,
        title: _t(context, 'Engineer support', 'دعم المهندس'),
        sub: _t(
            context, 'Free, before and after you buy', 'مجاناً قبل الشراء وبعده'),
        onTap: (() => context.push(AppRoutes.experts)) as VoidCallback?,
      ),
      (
        icon: Icons.storefront_outlined,
        title: _t(context, 'Palestinian companies', 'شركات فلسطينية'),
        sub: _t(context, 'Local nurseries and suppliers',
            'مشاتل وشركات مواد زراعية محلية'),
        onTap: null as VoidCallback?,
      ),
      (
        icon: Icons.agriculture_outlined,
        title: _t(context, 'All farm supplies', 'جميع مستلزمات الزراعة'),
        sub: _t(context, 'Plants, seeds, tools, treatments',
            'نباتات، بذور، أدوات، علاجات'),
        onTap: (() => tabs.go(ShellTab.store)) as VoidCallback?,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                _t(context, 'Why SmartPlant?', 'لماذا سمارت بلانت؟'),
                style: SpTypography.titleMd.copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: SpPal.ink,
                ),
              ),
              const SizedBox(width: 12),
              Container(width: 48, height: 2, color: kSpLine),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _t(context, 'What you get when you shop with us',
                'مزايا وخدمات تحصل عليها معنا'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(builder: (context, c) {
            // Phones: four small ones a row (two rows in all).
            final small = c.maxWidth < 520;
            final perRow = c.maxWidth >= 900
                ? 4
                : c.maxWidth >= 520
                    ? 3
                    : 4;
            final gap = small ? 6.0 : 12.0;
            final w = (c.maxWidth - (perRow - 1) * gap) / perRow;
            return Wrap(
              spacing: gap,
              runSpacing: small ? 12 : 22,
              children: [
                for (final x in items)
                  SizedBox(
                    width: w,
                    child: _Feature(
                      icon: x.icon,
                      title: x.title,
                      sub: x.sub,
                      onTap: x.onTap,
                      small: small,
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.sub,
    this.onTap,
    this.small = false,
  });

  final bool small;
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(
            vertical: small ? 4 : 6, horizontal: small ? 1 : 4),
        child: Column(
          children: [
            // Soft circle, lighter at the top, with the icon in it.
            Container(
              width: small ? 56 : 104,
              height: small ? 56 : 104,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFE3EBD6)],
                ),
              ),
              child: Icon(icon,
                  size: small ? 26 : 48, color: const Color(0xFF4F7D1A)),
            ),
            SizedBox(height: small ? 6 : 12),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: (small ? SpTypography.labelSm : SpTypography.titleMd)
                  .copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            // Phones: the title is enough.
            if (!small) ...[
              const SizedBox(height: 4),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
