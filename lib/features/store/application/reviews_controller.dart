import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_provider.dart';
import '../../orders/application/orders_controller.dart';

class ProductReview {
  const ProductReview({
    required this.productId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
  });

  final String productId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;
}

class ReviewsController extends Notifier<List<ProductReview>> {
  // TODO(data layer): GET/POST /products/{id}/reviews.
  @override
  List<ProductReview> build() {
    final now = DateTime.now();
    return [
      ProductReview(
        productId: 'monstera',
        author: 'Omar Khaled',
        stars: 5,
        text: 'وصلت مغلفة منيح وأكبر من الصورة. بعد شهر طلعت ورقة جديدة.',
        date: now.subtract(const Duration(days: 12)),
      ),
      ProductReview(
        productId: 'olive-tree',
        author: 'Lina Saleh',
        stars: 5,
        text: 'زيتونة نبالي صحية، حطيتها بالبلكونة وماشية تمام.',
        date: now.subtract(const Duration(days: 30)),
      ),
      ProductReview(
        productId: 'peace-lily',
        author: 'Adam Nasser',
        stars: 4,
        text: 'حلوة، بس الأصيص البلاستيك صغير شوي عليها.',
        date: now.subtract(const Duration(days: 8)),
      ),
    ];
  }

  void add(ProductReview review) => state = [review, ...state];
}

final reviewsProvider =
    NotifierProvider<ReviewsController, List<ProductReview>>(
        ReviewsController.new);

/// Only customers who received the product (and haven't reviewed it yet)
/// may write a review.
final canReviewProvider = Provider.family<bool, String>((ref, productId) {
  final me = ref.watch(sessionProvider).name;
  final bought = ref.watch(myOrdersProvider).any(
        (o) =>
            o.status == OrderStatus.delivered &&
            o.items.any((i) => i.productId == productId),
      );
  final already = ref
      .watch(reviewsProvider)
      .any((r) => r.productId == productId && r.author == me);
  return bought && !already;
});
