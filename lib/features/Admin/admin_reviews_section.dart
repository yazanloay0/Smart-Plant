import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/reviews_controller.dart';
import '../store/application/store_controller.dart';
import '../store/presentation/widgets/product_reviews.dart';

/// Admin: every product review, with a filter for low ratings and a delete
/// button for abusive or fake ones.
class AdminReviewsSection extends ConsumerStatefulWidget {
  const AdminReviewsSection({super.key});

  @override
  ConsumerState<AdminReviewsSection> createState() =>
      _AdminReviewsSectionState();
}

class _AdminReviewsSectionState extends ConsumerState<AdminReviewsSection> {
  bool _lowOnly = false;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;

    final products = ref.watch(storeControllerProvider).products;
    final byId = {for (final p in products) p.id: p};
    final all = [...ref.watch(reviewsProvider)]
      ..sort((a, b) => b.date.compareTo(a.date));
    final low = all.where((r) => r.stars <= 2).length;
    final shown = _lowOnly ? all.where((r) => r.stars <= 2).toList() : all;
    final summary = RatingSummary.of(all);

    Widget filter(String label, bool value) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: _lowOnly == value,
            onSelected: (_) => setState(() => _lowOnly = value),
            selectedColor: SpPal.ink,
            labelStyle: SpTypography.labelMd.copyWith(
              color: _lowOnly == value ? Colors.white : SpPal.ink,
            ),
            backgroundColor: SpPal.card,
            side: const BorderSide(color: kSpLine),
            showCheckmark: false,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (all.isNotEmpty) ...[
          RatingSummaryCard(summary: summary),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            filter(t('All (${all.length})', 'الكل (${all.length})'), false),
            filter(t('1-2 stars ($low)', 'نجمة أو نجمتان ($low)'), true),
          ],
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Text(
            t('No reviews here.', 'لا توجد تقييمات.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final r in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProductReviewCard(
              review: r,
              header: byId[r.productId] == null
                  ? r.productId
                  : '${byId[r.productId]!.name} · ${byId[r.productId]!.nursery}',
              actions: [
                ReviewAction(
                  label: t('Delete', 'حذف'),
                  icon: Icons.delete_outline,
                  color: SpPal.red,
                  onPressed: () async {
                    final ok = await confirmDeleteReview(
                      context,
                      message: t(
                        'Delete ${r.author}\'s review? Use this for abusive or fake reviews.',
                        'هل تريد حذف تقييم ${r.author}؟ استخدم الحذف للتعليقات المسيئة أو الوهمية فقط.',
                      ),
                    );
                    if (!ok) return;
                    ref.read(reviewsProvider.notifier).remove(r.id);
                    if (context.mounted) {
                      spSnack(context, t('Review deleted', 'تم حذف التقييم'));
                    }
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
