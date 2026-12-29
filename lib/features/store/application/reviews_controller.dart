import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/server_status.dart';

import '../../../core/session/session_provider.dart';

/// The selling company's public answer under a review.
class ReviewReply {
  const ReviewReply({
    required this.author,
    required this.text,
    required this.date,
  });

  final String author;
  final String text;
  final DateTime date;
}

class ProductReview {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
    this.editedAt,
    this.reply,
    this.verified = false,
  });

  final String id;
  final String productId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;
  final DateTime? editedAt;
  final ReviewReply? reply;

  /// The author received this product in an order ("bought it" badge).
  final bool verified;

  ProductReview copyWith({
    int? stars,
    String? text,
    DateTime? editedAt,
    ReviewReply? reply,
    bool clearReply = false,
  }) =>
      ProductReview(
        id: id,
        productId: productId,
        author: author,
        stars: stars ?? this.stars,
        text: text ?? this.text,
        date: date,
        editedAt: editedAt ?? this.editedAt,
        reply: clearReply ? null : (reply ?? this.reply),
        verified: verified,
      );
}

class ReviewsController extends Notifier<List<ProductReview>> {
  String? get _token => ref.read(sessionProvider).token;

  /// Reviews are public, so they load even before signing in.
  Future<void> load() async {
    try {
      final rows = await apiSend('GET', '/reviews') as List;
      state = [for (final r in rows) _fromJson(r as Map<String, dynamic>)];
    } on ApiException catch (e) {
      debugPrint('Reviews: not loaded (${e.code}).');
    }
  }

  static ProductReview _fromJson(Map<String, dynamic> j) {
    DateTime? time(Object? v) =>
        v == null ? null : DateTime.parse(v as String).toLocal();
    final reply = j['reply'] as Map<String, dynamic>?;
    return ProductReview(
      id: j['id'] as String,
      productId: j['productId'] as String,
      author: j['author'] as String,
      stars: (j['stars'] as num).toInt(),
      text: j['body'] as String,
      date: time(j['createdAt'])!,
      editedAt: time(j['editedAt']),
      verified: j['verified'] == true,
      reply: reply == null
          ? null
          : ReviewReply(
              author: reply['author'] as String,
              text: reply['body'] as String,
              date: time(reply['date'])!,
            ),
    );
  }

  Future<String?> _save(String method, String path, [Object? body]) async {
    if (_token == null) return 'no_token';
    try {
      final r = await apiSend(method, path, token: _token, body: body);
      if (r is Map<String, dynamic> && r['id'] != null) {
        final review = _fromJson(r);
        final exists = state.any((x) => x.id == review.id);
        state = exists
            ? [for (final x in state) x.id == review.id ? review : x]
            : [review, ...state];
      }
      return null;
    } on ApiException catch (e) {
      await load();
      return e.code;
    }
  }

  @override
  List<ProductReview> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return const [];
  }

  /// Adds the signed-in customer's review. Returns an error code, or null.
  Future<String?> add({
    required String productId,
    required int stars,
    required String text,
  }) =>
      _save('POST', '/reviews',
          {'productId': productId, 'stars': stars, 'body': text});

  /// For changes that show at once: says so if one could not be saved.
  Future<void> _saveShown(String method, String path, [Object? body]) async {
    if (await _save(method, path, body) != null) noteUnsaved();
  }

  void _update(String id, ProductReview Function(ProductReview) f) =>
      state = [for (final r in state) r.id == id ? f(r) : r];

  void edit(String id, int stars, String text) {
    _update(
      id,
      (r) => r.copyWith(stars: stars, text: text, editedAt: DateTime.now()),
    );
    _saveShown('PATCH', '/reviews/$id', {'stars': stars, 'body': text});
  }

  void remove(String id) {
    state = [
      for (final r in state)
        if (r.id != id) r,
    ];
    _saveShown('DELETE', '/reviews/$id');
  }

  void reply(String id, String company, String text) {
    _update(
      id,
      (r) => r.copyWith(
        reply: ReviewReply(author: company, text: text, date: DateTime.now()),
      ),
    );
    _saveShown('PUT', '/reviews/$id/reply', {'body': text});
  }

  void removeReply(String id) {
    _update(id, (r) => r.copyWith(clearReply: true));
    _saveShown('DELETE', '/reviews/$id/reply');
  }
}

final reviewsProvider =
    NotifierProvider<ReviewsController, List<ProductReview>>(
        ReviewsController.new);

/// Reviews of one product, newest first.
final productReviewsProvider =
    Provider.family<List<ProductReview>, String>((ref, productId) {
  return [
    for (final r in ref.watch(reviewsProvider))
      if (r.productId == productId) r,
  ]..sort((a, b) => b.date.compareTo(a.date));
});

/// Average and count, worked out from the reviews themselves.
class RatingSummary {
  const RatingSummary({required this.average, required this.byStars});

  /// Index 0 = one star ... index 4 = five stars.
  final List<int> byStars;
  final double average;

  int get count => byStars.fold(0, (a, b) => a + b);

  static RatingSummary of(Iterable<ProductReview> reviews) {
    final by = List<int>.filled(5, 0);
    var sum = 0;
    for (final r in reviews) {
      by[r.stars.clamp(1, 5) - 1]++;
      sum += r.stars;
    }
    final n = by.fold(0, (a, b) => a + b);
    return RatingSummary(average: n == 0 ? 0 : sum / n, byStars: by);
  }
}

final productRatingProvider =
    Provider.family<RatingSummary, String>((ref, productId) {
  return RatingSummary.of(ref.watch(productReviewsProvider(productId)));
});

/// The signed-in customer's review of this product, if any.
final myReviewProvider =
    Provider.family<ProductReview?, String>((ref, productId) {
  final me = ref.watch(sessionProvider).name;
  for (final r in ref.watch(productReviewsProvider(productId))) {
    if (r.author == me) return r;
  }
  return null;
});

final canReviewProvider = Provider.family<bool, String>((ref, productId) {
  final session = ref.watch(sessionProvider);
  return session.signedIn &&
      session.role == SessionRole.customer &&
      ref.watch(myReviewProvider(productId)) == null;
});
