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
              Flexible(
                child: Text(
                  _t(context, 'Why SmartPlanet?', 'لماذا سمارت بلانت؟'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.titleMd.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: SpPal.ink,
                  ),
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
            const perRow = 4;
            final gap = c.maxWidth < 520 ? 6.0 : 12.0;
            final w = (c.maxWidth - (perRow - 1) * gap) / perRow;
            return Wrap(
              spacing: gap,
              runSpacing: c.maxWidth < 520 ? 12 : 20,
              children: [
                for (final x in items)
                  SizedBox(
                    width: w,
                    child: _Feature(
                      icon: x.icon,
                      title: x.title,
                      sub: x.sub,
                      onTap: x.onTap,
                      width: w,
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
    required this.width,
  });

  /// The tile's width; everything inside is sized from it.
  final double width;
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circle = (width * 0.56).clamp(48.0, 104.0);
    final roomy = width >= 150;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4, horizontal: roomy ? 4 : 1),
        child: Column(
          children: [
            // Soft circle, lighter at the top, with the icon in it.
            Container(
              width: circle,
              height: circle,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFE3EBD6)],
                ),
              ),
              child: Icon(icon,
                  size: circle * 0.46, color: const Color(0xFF4F7D1A)),
            ),
            SizedBox(height: roomy ? 10 : 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: roomy ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              style: (roomy ? SpTypography.labelLg : SpTypography.labelSm)
                  .copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            if (roomy) ...[
              const SizedBox(height: 3),
              Text(
                sub,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
