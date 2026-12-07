import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/reviews_controller.dart';
import '../store/application/store_controller.dart';
import '../../core/widgets/sp_auto_grid.dart';
import '../store/presentation/widgets/product_reviews.dart';

/// Company dashboard: reviews of this company's products, with a reply
/// button. Unanswered reviews come first.
class VendorReviewsSection extends ConsumerWidget {
  const VendorReviewsSection({
    super.key,
    required this.company,
    required this.products,
  });

  final String company;
  final List<StoreProduct> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;

    final names = {for (final p in products) p.id: p.name};
    final reviews = [
      for (final r in ref.watch(reviewsProvider))
        if (names.containsKey(r.productId)) r,
    ]..sort((a, b) {
        final byReply = (a.reply == null ? 0 : 1) - (b.reply == null ? 0 : 1);
        return byReply != 0 ? byReply : b.date.compareTo(a.date);
      });
    final summary = RatingSummary.of(reviews);
    final waiting = reviews.where((r) => r.reply == null).length;
    final ctrl = ref.read(reviewsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: t('Product reviews', 'تقييمات منتجاتي'),
          icon: Icons.star_outline_rounded,
          trailing: waiting == 0
              ? null
              : SpInkChip(
                  icon: Icons.circle,
                  iconColor: SpPal.red,
                  label: t('$waiting need a reply', '$waiting بانتظار الرد'),
                ),
        ),
        const SizedBox(height: 10),
        if (reviews.isEmpty)
          Text(
            t('No reviews on your products yet.',
                'لا توجد تقييمات على منتجاتك بعد.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else ...[
          RatingSummaryCard(summary: summary),
          const SizedBox(height: 12),
          SpAutoGrid(
            minTile: 520,
            maxColumns: 3,
            children: [
              for (final r in reviews)
                ProductReviewCard(
                  review: r,
                  header: names[r.productId],
                  actions: [
                    ReviewAction(
                      label: r.reply == null
                          ? t('Reply', 'رد')
                          : t('Edit reply', 'تعديل الرد'),
                      icon: Icons.reply_outlined,
                      onPressed: () => showReplySheet(
                        context,
                        customer: r.author,
                        initial: r.reply?.text ?? '',
                        onSubmit: (text) {
                          ctrl.reply(r.id, company, text);
                          spSnack(context, t('Reply published', 'تم نشر الرد'));
                        },
                      ),
                    ),
                    if (r.reply != null)
                      ReviewAction(
                        label: t('Remove reply', 'حذف الرد'),
                        icon: Icons.delete_outline,
                        color: SpPal.red,
                        onPressed: () => ctrl.removeReply(r.id),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}
