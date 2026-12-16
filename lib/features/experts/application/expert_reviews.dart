import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'experts_controller.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';

class ExpertReview {
  const ExpertReview({
    required this.expertId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
    this.isNew = false,
    this.id,
    this.reply,
  });

  /// Server id (null for samples).
  final String? id;

  /// The engineer's answer.
  final String? reply;

  ExpertReview withReply(String? r) => ExpertReview(
        expertId: expertId,
        author: author,
        stars: stars,
        text: text,
        date: date,
        isNew: isNew,
        id: id,
        reply: r,
      );

  /// Written in the app (not part of the expert's imported history).
  final bool isNew;
  final String expertId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;
}

class ExpertReviewsController extends Notifier<List<ExpertReview>> {
  bool fromServer = false;

  Future<void> load() async {
    try {
      await ref.read(expertsProvider.notifier).ready();
      final rows = await apiSend('GET', '/experts/reviews') as List;
      final experts = ref.read(expertsProvider.notifier);
      fromServer = true;
      state = [
        for (final r in rows.cast<Map<String, dynamic>>())
          ExpertReview(
            id: '${r['id']}',
            reply: r['reply'] as String?,
            expertId: experts.appIdFor(r['expertId'] as String),
            author: r['author'] as String,
            stars: (r['stars'] as num).toInt(),
            text: r['body'] as String,
            date: DateTime.parse(r['createdAt'] as String).toLocal(),
          ),
      ];
    } on ApiException catch (e) {
      debugPrint('Engineer reviews: using samples (${e.code}).');
    }
  }

  @override
  List<ExpertReview> build() {
    Future.microtask(load);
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

  /// The engineer answers a review ('' removes the answer).
  Future<void> reply(ExpertReview review, String text) async {
    final t = text.trim();
    state = [
      for (final r in state)
        if (identical(r, review)) r.withReply(t.isEmpty ? null : t) else r,
    ];
    final token = ref.read(sessionProvider).token;
    if (!fromServer || review.id == null || token == null) return;
    try {
      await apiSend('POST', '/experts/reviews/${review.id}/reply',
          token: token, body: {'reply': t});
    } on ApiException catch (e) {
      debugPrint('Reply not saved (${e.code}).');
      await load();
      rethrow;
    }
  }

  void add(ExpertReview review) {
    state = [review, ...state];
    final experts = ref.read(expertsProvider.notifier);
    final sid = experts.serverIdOf(review.expertId);
    final token = ref.read(sessionProvider).token;
    if (!fromServer || sid == null || token == null) return;
    apiSend('POST', '/experts/$sid/reviews',
        token: token,
        body: {'stars': review.stars, 'body': review.text}).then((_) async {
      // The engineer's rating is worked out on the server.
      await experts.load();
      await load();
    }).catchError((Object e) {
      debugPrint('Engineer review not saved ($e).');
      load();
    });
  }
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
