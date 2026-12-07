import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/session/session_provider.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../experts/chat_extras.dart';
import '../../application/reviews_controller.dart';
import '../../application/store_controller.dart';

// Product reviews: the summary and list on the product page, plus the card,
// reply sheet and delete prompt that the company and admin screens reuse.

bool _isAr(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _isAr(c) ? ar : en;

String _avg(double v) => v.toStringAsFixed(1);

/// "4.7 · 3 reviews" or "No reviews yet", from the real reviews.
class ProductRatingLine extends ConsumerWidget {
  const ProductRatingLine({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(productRatingProvider(productId));
    final l10n = AppLocalizations.of(context)!;
    if (r.count == 0) {
      return Text(
        _t(context, 'No reviews yet', 'لا تقييمات بعد'),
        style: SpTypography.labelMd.copyWith(color: SpPal.muted),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: SpPal.amber, size: 20),
        const SizedBox(width: 4),
        Text(
          '${_avg(r.average)} · ${l10n.productReviews(r.count)}',
          style: SpTypography.labelMd.copyWith(color: SpPal.ink),
        ),
      ],
    );
  }
}

/// Big average, stars, and one bar per star level.
class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({super.key, required this.summary});

  final RatingSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final most = summary.byStars.fold(0, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: spInkCard(radius: 14),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                _avg(summary.average),
                style: SpTypography.headlineLgMobile.copyWith(
                  fontSize: 40,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: SpPal.ink,
                ),
              ),
              const SizedBox(height: 6),
              Stars(value: summary.average.round(), size: 16),
              const SizedBox(height: 4),
              Text(
                l10n.productReviews(summary.count),
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (var s = 5; s >= 1; s--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          child: Text(
                            '$s',
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                        ),
                        const Icon(Icons.star_rounded,
                            size: 13, color: SpPal.amber),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              minHeight: 7,
                              value:
                                  most == 0 ? 0 : summary.byStars[s - 1] / most,
                              backgroundColor: SpPal.stone,
                              color: SpPal.amber,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 18,
                          child: Text(
                            '${summary.byStars[s - 1]}',
                            textAlign: TextAlign.end,
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One review with the company reply under it. [header] shows above the
/// author (the product name on the company and admin screens); [actions]
/// sit at the bottom.
class ProductReviewCard extends StatelessWidget {
  const ProductReviewCard({
    super.key,
    required this.review,
    this.header,
    this.actions = const [],
    this.highlight = false,
  });

  final ProductReview review;
  final String? header;
  final List<Widget> actions;

  /// The signed-in customer's own review.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final r = review;
    final date = MaterialLocalizations.of(context).formatMediumDate(r.date);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? SpPal.green.withValues(alpha: 0.06) : SpPal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? SpPal.green.withValues(alpha: 0.35) : kSpLine,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[
            Text(
              header!,
              style: SpTypography.labelMd.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: SpPal.stone,
                child: Text(
                  r.author.isEmpty ? '?' : r.author.characters.first,
                  style: SpTypography.labelLg.copyWith(color: SpPal.ink),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      highlight
                          ? _t(context, 'Your review', 'تقييمك')
                          : r.author,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          r.editedAt == null
                              ? date
                              : '$date · ${_t(context, 'edited', 'معدّل')}',
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                        if (r.verified)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified,
                                  size: 13, color: SpPal.green),
                              const SizedBox(width: 3),
                              Text(
                                _t(context, 'Bought it', 'اشترى المنتج'),
                                style: SpTypography.labelSm.copyWith(
                                  color: SpPal.green,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Stars(value: r.stars),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            r.text,
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.5),
          ),
          if (r.reply != null) ...[
            const SizedBox(height: 10),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: SpPal.stone.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(width: 3, color: SpPal.green),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.storefront_outlined,
                                    size: 15, color: SpPal.green),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _t(context, 'Reply from ${r.reply!.author}',
                                        'رد ${r.reply!.author}'),
                                    style: SpTypography.labelMd.copyWith(
                                      color: SpPal.green,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              r.reply!.text,
                              style: SpTypography.bodyMd
                                  .copyWith(color: SpPal.ink, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Small text button used under review cards.
class ReviewAction extends StatelessWidget {
  const ReviewAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = SpPal.green,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17, color: color),
      label: Text(
        label,
        style: SpTypography.labelMd.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Asks before deleting; returns true when confirmed.
Future<bool> confirmDeleteReview(BuildContext context,
    {String? message}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: SpPal.paper,
      title: Text(_t(c, 'Delete review?', 'حذف التقييم؟')),
      content: Text(
        message ?? _t(c, 'This can\'t be undone.', 'لا يمكن استرجاعه بعد الحذف.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(_t(c, 'Cancel', 'إلغاء')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(
            _t(c, 'Delete', 'حذف'),
            style: const TextStyle(color: SpPal.red),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Company reply sheet.
Future<void> showReplySheet(
  BuildContext context, {
  required String customer,
  String initial = '',
  required void Function(String text) onSubmit,
}) async {
  final text = TextEditingController(text: initial);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(c).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SpTatreezBand.subtle(cell: 2),
          const SizedBox(height: 14),
          Text(
            _t(c, 'Reply to $customer', 'رد على $customer'),
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _t(c, 'Your reply is public under the review.',
                'سيظهر ردك للجميع أسفل التقييم.'),
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 12),
          SpInkField(
            controller: text,
            label: _t(c, 'Reply', 'الرد'),
            maxLines: 3,
            autofocus: true,
          ),
          const SizedBox(height: 16),
          SpInkButton(
            label: _t(c, 'Publish reply', 'نشر الرد'),
            expand: true,
            onPressed: () {
              if (text.text.trim().isEmpty) return;
              Navigator.pop(c, true);
            },
          ),
        ],
      ),
    ),
  );
  if (ok == true) onSubmit(text.text.trim());
  // The sheet is still animating closed and its field still listens to
  // the controller, so dispose it once the animation is over.
  Future<void>.delayed(const Duration(milliseconds: 500), text.dispose);
}

/// The reviews block on the product page: the summary, a box to rate and
/// comment right there (any signed-in customer, once), then the comments.
class ProductReviewsSection extends ConsumerStatefulWidget {
  const ProductReviewsSection({super.key, required this.product});

  final StoreProduct product;

  @override
  ConsumerState<ProductReviewsSection> createState() =>
      _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends ConsumerState<ProductReviewsSection> {
  /// Comments shown before "Show all".
  static const _firstPage = 4;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final product = widget.product;
    final session = ref.watch(sessionProvider);
    final all = ref.watch(productReviewsProvider(product.id));
    final summary = ref.watch(productRatingProvider(product.id));
    final mine = ref.watch(myReviewProvider(product.id));
    final canReview = ref.watch(canReviewProvider(product.id));
    final ctrl = ref.read(reviewsProvider.notifier);
    final others = [
      for (final r in all)
        if (r.id != mine?.id) r,
    ];
    final shown = _showAll ? others : others.take(_firstPage).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: summary.count == 0
              ? l10n.reviewsTitle
              : '${l10n.reviewsTitle} (${summary.count})',
          icon: Icons.star_outline_rounded,
        ),
        const SizedBox(height: 10),
        if (summary.count > 0) ...[
          RatingSummaryCard(summary: summary),
          const SizedBox(height: 12),
        ],
        if (canReview)
          _ReviewComposer(
            onSubmit: (stars, text) => ctrl.add(
              productId: product.id,
              author: session.name,
              stars: stars,
              text: text,
            ),
          )
        else if (!session.signedIn)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: spInkCard(color: SpPal.stone),
            child: Row(
              children: [
                const Icon(Icons.rate_review_outlined, color: SpPal.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _t(context, 'Sign in to rate and comment.',
                        'سجّل الدخول للتقييم وكتابة تعليق.'),
                    style: SpTypography.labelLg.copyWith(color: SpPal.ink),
                  ),
                ),
              ],
            ),
          ),
        if (mine != null)
          ProductReviewCard(
            review: mine,
            highlight: true,
            actions: [
              ReviewAction(
                label: _t(context, 'Edit', 'تعديل'),
                icon: Icons.edit_outlined,
                onPressed: () => showReviewSheet(
                  context,
                  title: _t(context, 'Edit your review', 'عدّل تقييمك'),
                  initialStars: mine.stars,
                  initialText: mine.text,
                  submitLabel: _t(context, 'Save', 'حفظ'),
                  onSubmit: (stars, text) {
                    ctrl.edit(mine.id, stars, text);
                    spSnack(context,
                        _t(context, 'Review updated', 'تم تعديل التقييم'));
                  },
                ),
              ),
              ReviewAction(
                label: _t(context, 'Delete', 'حذف'),
                icon: Icons.delete_outline,
                color: SpPal.red,
                onPressed: () async {
                  if (await confirmDeleteReview(context)) {
                    ctrl.remove(mine.id);
                    if (context.mounted) {
                      spSnack(context,
                          _t(context, 'Review deleted', 'تم حذف التقييم'));
                    }
                  }
                },
              ),
            ],
          ),
        const SizedBox(height: 14),
        if (all.isEmpty)
          Text(
            _t(context, 'No comments yet. Be the first!',
                'لا توجد تعليقات بعد. كن أول من يعلّق.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final r in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProductReviewCard(review: r),
          ),
        if (others.length > _firstPage)
          Center(
            child: TextButton.icon(
              key: const Key('reviews-show-all'),
              onPressed: () => setState(() => _showAll = !_showAll),
              icon: Icon(_showAll ? Icons.expand_less : Icons.expand_more),
              label: Text(
                _showAll
                    ? _t(context, 'Show less', 'عرض أقل')
                    : _t(context, 'Show all ${others.length} comments',
                        'كل التعليقات (${others.length})'),
              ),
              style: TextButton.styleFrom(foregroundColor: SpPal.green),
            ),
          ),
      ],
    );
  }
}

/// Stars and a comment, right on the page.
class _ReviewComposer extends StatefulWidget {
  const _ReviewComposer({required this.onSubmit});

  /// Returns an error code, or null when saved.
  final Future<String?> Function(int stars, String text) onSubmit;

  @override
  State<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<_ReviewComposer> {
  final _text = TextEditingController();
  int _stars = 0;
  bool _sending = false;
  String? _error;

  static const _labelsAr = ['', 'سيء', 'ضعيف', 'عادي', 'جيد', 'ممتاز'];
  static const _labelsEn = ['', 'Bad', 'Poor', 'OK', 'Good', 'Excellent'];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (_stars == 0 || text.isEmpty) {
      setState(() => _error = _stars == 0
          ? _t(context, 'Choose the stars first.', 'اختر عدد النجوم أولاً.')
          : _t(context, 'Write a few words.', 'اكتب بضع كلمات.'));
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.onSubmit(_stars, text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _error = error == 'already_reviewed'
            ? _t(context, 'You already reviewed it.', 'لقد قيّمت هذا المنتج مسبقاً.')
            : _t(context, 'Not sent, try again.', 'تعذّر الإرسال، يرجى المحاولة مرة أخرى.');
      });
      return;
    }
    spSnack(context, AppLocalizations.of(context)!.reviewThanks);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(context, 'Rate it and leave a comment',
                'قيّم المنتج واكتب تعليقك'),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                InkWell(
                  key: Key('compose-star-$i'),
                  onTap: () => setState(() => _stars = i),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(
                      i <= _stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 32,
                      color: i <= _stars ? SpPal.amber : SpPal.muted,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              if (_stars > 0)
                Text(
                  _isAr(context) ? _labelsAr[_stars] : _labelsEn[_stars],
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.amber,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SpInkField(
            key: const Key('compose-text'),
            controller: _text,
            label: _t(context, 'Your comment', 'تعليقك'),
            hint: _t(context, 'What did you like? How is it doing?',
                'ما الذي أعجبك؟ وكيف كانت تجربتك؟'),
            maxLines: 3,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: SpTypography.labelMd.copyWith(color: SpPal.red),
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SpInkButton(
              key: const Key('compose-send'),
              label: _sending
                  ? _t(context, 'Sending…', 'جارٍ الإرسال…')
                  : _t(context, 'Post', 'نشر'),
              icon: Icons.send,
              onPressed: _sending ? null : _send,
            ),
          ),
        ],
      ),
    );
  }
}
