import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/session_provider.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_image.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../core/widgets/sp_auto_grid.dart';
import '../../../auth/presentation/account_gate.dart';

// Questions and answers on products. A customer asks on the product page;
// the question goes to the company that sells the product, which answers
// from its dashboard ("Customer questions"). Everyone sees both.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

class ProductQuestion {
  const ProductQuestion({
    required this.id,
    required this.productId,
    required this.productName,
    required this.body,
    required this.askedBy,
    required this.createdAt,
    this.productImage,
    this.answer,
    this.answeredAt,
    this.answeredByName,
    this.answeredByLogo,
    this.answeredByKind,
    this.mine = false,
    this.canAnswer = false,
    this.canDelete = false,
  });

  final String id;
  final String productId;
  final String productName;
  final String? productImage;
  final String body;
  final String askedBy;
  final DateTime createdAt;
  final String? answer;
  final DateTime? answeredAt;
  final String? answeredByName;
  final String? answeredByLogo;

  /// 'company', 'admin' or 'staff'.
  final String? answeredByKind;
  final bool mine;
  final bool canAnswer;
  final bool canDelete;

  bool get answered => answer != null;

  factory ProductQuestion.fromJson(Map<String, dynamic> j, {bool ar = true}) {
    final p = j['product'] as Map<String, dynamic>? ?? const {};
    final by = j['answeredBy'] as Map<String, dynamic>?;
    return ProductQuestion(
      id: j['id'] as String,
      productId: j['productId'] as String,
      productName: (ar ? p['nameAr'] : p['name']) as String? ?? '',
      productImage: p['image'] as String?,
      body: j['body'] as String,
      askedBy: j['askedBy'] as String? ?? '',
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      answer: j['answer'] as String?,
      answeredAt: j['answeredAt'] == null
          ? null
          : DateTime.parse(j['answeredAt'] as String).toLocal(),
      answeredByName: by?['name'] as String?,
      answeredByLogo: by?['logo'] as String?,
      answeredByKind: by?['kind'] as String?,
      mine: j['mine'] as bool? ?? false,
      canAnswer: j['canAnswer'] as bool? ?? false,
      canDelete: j['canDelete'] as bool? ?? false,
    );
  }
}

Future<List<ProductQuestion>> _fetch(String path, String? token) async {
  try {
    final rows = await apiSend('GET', path, token: token) as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        ProductQuestion.fromJson(r)
    ];
  } on ApiException {
    return const [];
  }
}

/// A product's questions, newest first.
final productQuestionsProvider =
    FutureProvider.family<List<ProductQuestion>, String>((ref, id) =>
        _fetch('/products/$id/questions', ref.watch(sessionProvider).token));

/// The signed-in company's (or the admin's) questions to answer.
final questionsInboxProvider = FutureProvider<List<ProductQuestion>>((ref) {
  final s = ref.watch(sessionProvider);
  if (s.token == null ||
      (s.role != SessionRole.vendor && s.role != SessionRole.admin)) {
    return Future.value(const []);
  }
  return _fetch('/questions/inbox', s.token);
});

/// How many questions are waiting for an answer (badge on the dashboard).
final openQuestionsCountProvider = Provider<int>((ref) =>
    (ref.watch(questionsInboxProvider).value ?? const <ProductQuestion>[])
        .where((q) => !q.answered)
        .length);

String _ago(BuildContext context, DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return _t(context, 'now', 'الآن');
  if (d.inHours < 1) {
    return _t(context, '${d.inMinutes} min', 'منذ ${d.inMinutes} دقيقة');
  }
  if (d.inDays < 1) {
    return _t(context, '${d.inHours} h', 'منذ ${d.inHours} ساعة');
  }
  if (d.inDays < 30) return _t(context, '${d.inDays} d', 'منذ ${d.inDays} يوم');
  return MaterialLocalizations.of(context).formatMediumDate(t);
}

/// "Questions & answers" on the product page: ask the company, and read
/// what others asked and what the company said.
class ProductQuestionsSection extends ConsumerStatefulWidget {
  const ProductQuestionsSection({
    super.key,
    required this.productId,
    required this.sellerName,
  });

  final String productId;
  final String sellerName;

  @override
  ConsumerState<ProductQuestionsSection> createState() =>
      _ProductQuestionsSectionState();
}

class _ProductQuestionsSectionState
    extends ConsumerState<ProductQuestionsSection> {
  final _text = TextEditingController();
  bool _sending = false;
  bool _all = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final body = _text.text.trim();
    final token = ref.read(sessionProvider).token;
    if (body.length < 3 || token == null) return;
    setState(() => _sending = true);
    try {
      await apiSend('POST', '/products/${widget.productId}/questions',
          token: token, body: {'body': body});
      _text.clear();
      ref.invalidate(productQuestionsProvider(widget.productId));
      if (mounted) {
        spSnack(
            context,
            _t(context, 'Sent to ${widget.sellerName}.',
                'تم إرسال السؤال إلى ${widget.sellerName}.'));
      }
    } on ApiException catch (e) {
      if (mounted) {
        spSnack(
          context,
          e.code == 'too_many'
              ? _t(context, 'Too many questions today.', 'لقد أرسلت عدداً كبيراً من الأسئلة اليوم.')
              : _t(context, 'Not sent.', 'تعذّر إرسال السؤال.'),
        );
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final list = ref.watch(productQuestionsProvider(widget.productId)).value ??
        const <ProductQuestion>[];
    final shown = _all ? list : list.take(3).toList();
    final canAsk =
        session.token != null && session.role == SessionRole.customer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(
              context,
              'Ask ${widget.sellerName} before you buy. The answer shows here '
                  'for everyone.',
              'اسأل ${widget.sellerName} قبل الشراء، وستظهر الإجابة هنا للجميع.'),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 12),
        if (canAsk)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('question-field'),
                  controller: _text,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 500,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: _t(context, 'e.g. Is it good for olive trees?',
                        'مثال: هل يناسب الزيتون؟ ما المساحة التي تكفيها العبوة؟'),
                    filled: true,
                    fillColor: SpPal.card,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: kSpLine),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: kSpLine),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: SpPal.green, width: 1.6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SpInkButton(
                key: const Key('question-send'),
                label: _sending
                    ? _t(context, 'Sending…', 'جارٍ الإرسال…')
                    : _t(context, 'Ask', 'اسأل'),
                icon: Icons.send,
                onPressed: _sending ? null : _ask,
              ),
            ],
          )
        else if (session.token == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('question-sign-in'),
              onPressed: () => showAccountSheet(context,
                  why: _t(context, 'Sign in to ask the company.',
                      'سجّل الدخول أو أنشئ حساباً لسؤال الشركة.')),
              icon: const Icon(Icons.login, size: 18),
              label: Text(
                _t(context, 'Sign in to ask a question.',
                    'سجّل الدخول لطرح سؤال.'),
                style: SpTypography.labelMd.copyWith(color: SpPal.green),
              ),
            ),
          ),
        const SizedBox(height: 14),
        if (list.isEmpty)
          Text(
            _t(context, 'No questions yet. Be the first to ask.',
                'لا توجد أسئلة بعد. كن أول من يسأل.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final q in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: QuestionCard(
              question: q,
              onChanged: () =>
                  ref.invalidate(productQuestionsProvider(widget.productId)),
            ),
          ),
        if (list.length > 3 && !_all)
          Center(
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(_t(context, 'All ${list.length} questions',
                  'كل الأسئلة (${list.length})')),
            ),
          ),
      ],
    );
  }
}

/// One question and its answer. The seller (or the admin) can answer it
/// right here; the asker can take it back while it has no answer.
class QuestionCard extends ConsumerStatefulWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.onChanged,
    this.showProduct = false,
  });

  final ProductQuestion question;
  final VoidCallback onChanged;

  /// In the company's inbox: which product it is about.
  final bool showProduct;

  @override
  ConsumerState<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends ConsumerState<QuestionCard> {
  final _answer = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  String? get _token => ref.read(sessionProvider).token;

  Future<void> _send() async {
    final text = _answer.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await apiSend('POST', '/questions/${widget.question.id}/answer',
          token: _token, body: {'answer': text});
      _answer.clear();
      widget.onChanged();
      ref.invalidate(questionsInboxProvider);
      ref.invalidate(productQuestionsProvider(widget.question.productId));
    } on ApiException {
      if (mounted) spSnack(context, _t(context, 'Not sent.', 'تعذّر الإرسال.'));
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _delete() async {
    try {
      await apiSend('DELETE', '/questions/${widget.question.id}',
          token: _token);
      widget.onChanged();
      ref.invalidate(questionsInboxProvider);
    } on ApiException {
      if (mounted) spSnack(context, _t(context, 'Not removed.', 'تعذّر الحذف.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showProduct)
            InkWell(
              onTap: () => context.push(AppRoutes.product(q.productId)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    if (q.productImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: spImage(q.productImage!, fit: BoxFit.cover),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        q.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // The question.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Mark(letter: 'س', color: SpPal.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.body,
                      style: SpTypography.bodyMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      '${q.mine ? _t(context, 'You', 'إنت') : q.askedBy} · '
                      '${_ago(context, q.createdAt)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              if (q.canDelete)
                IconButton(
                  tooltip: _t(context, 'Remove', 'حذف'),
                  visualDensity: VisualDensity.compact,
                  onPressed: _delete,
                  icon: const Icon(Icons.close, size: 18, color: SpPal.muted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // The answer, or waiting for it, or the box to write it.
          if (q.answered)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SpPal.green.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (q.answeredByLogo != null)
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: kSpLine),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: spImage(q.answeredByLogo!, fit: BoxFit.cover),
                    )
                  else
                    const _Mark(letter: 'ج', color: SpPal.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                q.answeredByName ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SpTypography.labelMd.copyWith(
                                  color: SpPal.green,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.verified,
                                size: 14, color: SpPal.green),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          q.answer!,
                          style: SpTypography.bodyMd
                              .copyWith(color: SpPal.ink, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (q.canAnswer)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: Key('answer-field-${q.id}'),
                    controller: _answer,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                    decoration: InputDecoration(
                      counterText: '',
                      isDense: true,
                      hintText:
                          _t(context, 'Write the answer…', 'اكتب الإجابة…'),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: kSpLine),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SpInkButton(
                  key: Key('answer-send-${q.id}'),
                  label: _sending
                      ? _t(context, 'Sending…', 'جارٍ الإرسال…')
                      : _t(context, 'Answer', 'إجابة'),
                  icon: Icons.reply,
                  onPressed: _sending ? null : _send,
                ),
              ],
            )
          else
            Row(
              children: [
                const Icon(Icons.schedule, size: 15, color: SpPal.amber),
                const SizedBox(width: 6),
                Text(
                  _t(context, 'Waiting for the company to answer',
                      'بانتظار رد الشركة'),
                  style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Text(
          letter,
          style: SpTypography.labelLg.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

/// The company's "Customer questions": waiting ones first, each with a box
/// to answer; answered ones below.
class QuestionsInbox extends ConsumerWidget {
  const QuestionsInbox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(questionsInboxProvider);
    final list = async.value ?? const <ProductQuestion>[];
    final open = list.where((q) => !q.answered).toList();
    final done = list.where((q) => q.answered).toList();
    if (async.isLoading && list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator(color: SpPal.green)),
      );
    }
    Widget title(String text) => Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 10),
          child: Text(
            text,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(
              context,
              'Customers ask about your products before buying. Your answer '
                  'shows on the product page for everyone.',
              'يسأل العملاء عن منتجاتكم قبل الشراء، وتظهر إجاباتكم في صفحة المنتج للجميع.'),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 14),
        if (list.isEmpty)
          Text(
            _t(context, 'No questions yet.', 'لا توجد أسئلة بعد.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        if (open.isNotEmpty) ...[
          title(_t(context, 'Waiting for your answer (${open.length})',
              'بانتظار إجابتكم (${open.length})')),
          SpAutoGrid(
            minTile: 520,
            maxColumns: 3,
            children: [
              for (final q in open)
                QuestionCard(
                  question: q,
                  showProduct: true,
                  onChanged: () => ref.invalidate(questionsInboxProvider),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        if (done.isNotEmpty) ...[
          title(_t(context, 'Answered (${done.length})',
              'تمت الإجابة عنها (${done.length})')),
          SpAutoGrid(
            minTile: 520,
            maxColumns: 3,
            children: [
              for (final q in done)
                QuestionCard(
                  question: q,
                  showProduct: true,
                  onChanged: () => ref.invalidate(questionsInboxProvider),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
