import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'experts_controller.dart';

class ExpertReview {
  const ExpertReview({
    required this.expertId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
    this.isNew = false,
  });

  /// Written in the app (not part of the expert's imported history).
  final bool isNew;
  final String expertId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;
}

class ExpertReviewsController extends Notifier<List<ExpertReview>> {
  // TODO(data layer): GET/POST /experts/{id}/reviews.
  @override
  List<ExpertReview> build() {
    final now = DateTime.now();
    return [
      ExpertReview(
        expertId: 'e1',
        author: 'Lina Saleh',
        stars: 5,
        text: 'شخّص مشكلة التينة من الصور وأعطاني برنامج تسميد واضح. '
            'بعد أسبوعين رجعت الأوراق خضرا.',
        date: now.subtract(const Duration(days: 6)),
      ),
      ExpertReview(
        expertId: 'e1',
        author: 'Adam Nasser',
        stars: 4,
        text: 'رد بسرعة وكان صبور معي. الزيارة تأخرت نص ساعة بس الشغل منيح.',
        date: now.subtract(const Duration(days: 19)),
      ),
    ];
  }

  void add(ExpertReview review) => state = [review, ...state];
}

final expertReviewsProvider =
    NotifierProvider<ExpertReviewsController, List<ExpertReview>>(
        ExpertReviewsController.new);

/// Rating and count: the expert's history plus reviews written in the app.
final expertRatingProvider =
    Provider.family<(double, int), String>((ref, expertId) {
  ref.watch(expertsProvider);
  final expert = ref.read(expertsProvider.notifier).byId(expertId);
  final added = [
    for (final r in ref.watch(expertReviewsProvider))
      if (r.expertId == expertId && r.isNew) r,
  ];
  final baseCount = expert?.reviewCount ?? 0;
  final count = baseCount + added.length;
  final sum = (expert?.rating ?? 0) * baseCount +
      added.fold<int>(0, (s, r) => s + r.stars);
  return (count == 0 ? 0.0 : sum / count, count);
});
