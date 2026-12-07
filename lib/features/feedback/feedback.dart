import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_hero_header.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../orders/application/orders_controller.dart';
import '../../core/widgets/sp_motion.dart';

// Complaints, suggestions and thanks to the SmartPlant admin. Anyone with an
// account writes one from "Complaints & feedback"; the admin reads them in
// its panel, replies and closes them, and the writer sees the reply here.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

enum FeedbackKind { complaint, suggestion, praise }

extension on FeedbackKind {
  String label(BuildContext c) => switch (this) {
        FeedbackKind.complaint => _t(c, 'Complaint', 'شكوى'),
        FeedbackKind.suggestion => _t(c, 'Suggestion', 'اقتراح'),
        FeedbackKind.praise => _t(c, 'Thanks', 'شكر'),
      };

  IconData get icon => switch (this) {
        FeedbackKind.complaint => Icons.report_gmailerrorred_outlined,
        FeedbackKind.suggestion => Icons.lightbulb_outline,
        FeedbackKind.praise => Icons.favorite_border,
      };

  String hint(BuildContext c) => switch (this) {
        FeedbackKind.complaint => _t(c, 'Something went wrong', 'يوجد خلل'),
        FeedbackKind.suggestion => _t(c, 'An idea to improve', 'فكرة للتحسين'),
        FeedbackKind.praise => _t(c, 'Something you liked', 'شيء أعجبك'),
      };

  Color get color => switch (this) {
        FeedbackKind.complaint => SpPal.red,
        FeedbackKind.suggestion => SpPal.amber,
        FeedbackKind.praise => SpPal.green,
      };
}

class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.kind,
    required this.subject,
    required this.body,
    required this.createdAt,
    required this.closed,
    this.orderId,
    this.reply,
    this.repliedAt,
    this.fromName,
    this.fromEmail,
    this.fromRole,
  });

  final String id;
  final FeedbackKind kind;
  final String subject;
  final String body;
  final String? orderId;
  final DateTime createdAt;
  final String? reply;
  final DateTime? repliedAt;
  final bool closed;

  /// Only the admin gets these.
  final String? fromName;
  final String? fromEmail;
  final String? fromRole;

  bool get replied => reply != null;

  factory FeedbackItem.fromJson(Map<String, dynamic> j) {
    final from = j['from'] as Map<String, dynamic>?;
    DateTime? date(Object? v) =>
        v == null ? null : DateTime.parse(v as String).toLocal();
    return FeedbackItem(
      id: j['id'] as String,
      kind: FeedbackKind.values.firstWhere((k) => k.name == j['kind'],
          orElse: () => FeedbackKind.complaint),
      subject: j['subject'] as String? ?? '',
      body: j['body'] as String? ?? '',
      orderId: j['orderId'] as String?,
      createdAt: date(j['createdAt'])!,
      reply: j['reply'] as String?,
      repliedAt: date(j['repliedAt']),
      closed: j['closed'] as bool? ?? false,
      fromName: from?['name'] as String?,
      fromEmail: from?['email'] as String?,
      fromRole: from?['role'] as String?,
    );
  }
}

Future<List<FeedbackItem>> _fetch(String path, String? token) async {
  if (token == null) return const [];
  try {
    final rows = await apiSend('GET', path, token: token) as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        FeedbackItem.fromJson(r)
    ];
  } on ApiException {
    return const [];
  }
}

/// What the signed-in person sent, newest first.
final myFeedbackProvider = FutureProvider<List<FeedbackItem>>(
    (ref) => _fetch('/feedback/mine', ref.watch(sessionProvider).token));

/// Admin: everything people sent.
final adminFeedbackProvider = FutureProvider<List<FeedbackItem>>((ref) {
  final s = ref.watch(sessionProvider);
  if (s.role != SessionRole.admin) return Future.value(const []);
  return _fetch('/feedback', s.token);
});

/// Admin: how many still wait for a reply (badge on the panel).
final openFeedbackCountProvider = Provider<int>((ref) =>
    (ref.watch(adminFeedbackProvider).value ?? const <FeedbackItem>[])
        .where((f) => !f.closed && !f.replied)
        .length);

String _when(BuildContext context, DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return _t(context, 'now', 'الآن');
  if (d.inHours < 1) {
    return _t(context, '${d.inMinutes} min ago', 'منذ ${d.inMinutes} دقيقة');
  }
  if (d.inDays < 1) {
    return _t(context, '${d.inHours} h ago', 'منذ ${d.inHours} ساعة');
  }
  if (d.inDays < 30) {
    return _t(context, '${d.inDays} d ago', 'منذ ${d.inDays} يوم');
  }
  return MaterialLocalizations.of(context).formatMediumDate(t);
}

InputDecoration _input(String hint) => InputDecoration(
      hintText: hint,
      counterText: '',
      filled: true,
      fillColor: SpPal.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        borderSide: const BorderSide(color: SpPal.green, width: 1.6),
      ),
    );

// ───────────────────────────── Page ─────────────────────────────

/// "Complaints & feedback" for customers (from the profile).
class FeedbackScreen extends ConsumerWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(myFeedbackProvider).value ?? const <FeedbackItem>[];
    final waiting = list.where((f) => !f.closed && !f.replied).length;
    final answered = list.where((f) => f.replied).length;
    return SpSubPage(
      title: _t(context, 'Complaints & feedback', 'الشكاوى والملاحظات'),
      maxWidth: 1180,
      header: SpHeroHeader(
        icon: Icons.support_agent_outlined,
        title: _t(context, 'Complaints & feedback', 'الشكاوى والملاحظات'),
        subtitle: _t(
            context,
            'Tell the SmartPlant team about a problem, an idea or something '
                'you liked. We read everything and reply here.',
            'أخبرنا عن مشكلة أو فكرة أو شيء أعجبك. يقرأ فريق سمارت بلانت كل '
                'الرسائل ويرد عليك هنا.'),
        colors: const [Color(0xFF6E1A22), Color(0xFFA8323C)],
        stats: [
          SpHeroStat('${list.length}', _t(context, 'sent', 'رسالة'),
              icon: Icons.mark_email_read_outlined),
          SpHeroStat('$waiting', _t(context, 'waiting', 'بانتظار الرد'),
              icon: Icons.hourglass_top_rounded),
          SpHeroStat('$answered', _t(context, 'answered', 'تم الرد'),
              icon: Icons.check_circle_outline),
        ],
      ),
      children: const [FeedbackPanel()],
    );
  }
}

/// The form and the list of what this person sent: side by side on wide
/// screens, one under the other on phones. Also used as a section in the
/// company, engineer and courier dashboards.
class FeedbackPanel extends ConsumerWidget {
  const FeedbackPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myFeedbackProvider);
    final list = mine.value ?? const <FeedbackItem>[];

    final history = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.history_rounded, size: 20, color: SpPal.ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _t(context, 'What you sent', 'رسائلك السابقة'),
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (list.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: SpPal.ink.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${list.length}',
                  style: SpTypography.labelMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (mine.isLoading && list.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: SpPal.green),
            ),
          )
        else if (list.isEmpty)
          const _NothingSent()
        else
          for (final f in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FeedbackCard(item: f),
            ),
      ],
    );

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 860) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FeedbackForm(),
            const SizedBox(height: 26),
            history,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(flex: 7, child: FeedbackForm()),
          const SizedBox(width: 24),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _HowItWorks(),
                const SizedBox(height: 22),
                history,
              ],
            ),
          ),
        ],
      );
    });
  }
}

/// Empty history: a soft box instead of one grey line.
class _NothingSent extends StatelessWidget {
  const _NothingSent();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kSpLine),
        color: SpPal.card.withValues(alpha: 0.6),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: SpPal.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.inbox_outlined, color: SpPal.green),
          ),
          const SizedBox(height: 10),
          Text(
            _t(context, 'Nothing sent yet', 'لم ترسل أي رسالة بعد'),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _t(context, 'What you send shows here with the reply.',
                'ستظهر رسائلك والردود عليها هنا.'),
            textAlign: TextAlign.center,
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
        ],
      ),
    );
  }
}

/// Wide screens: three short steps beside the form.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Icons.edit_note_rounded,
        _t(context, 'You write', 'تكتب إلينا'),
        _t(context, 'A short title and what happened.',
            'عنوان قصير ووصف لما حدث.'),
      ),
      (
        Icons.visibility_outlined,
        _t(context, 'The team reads it', 'تقرأها الإدارة'),
        _t(context, 'Usually within a day.', 'عادةً خلال يوم.'),
      ),
      (
        Icons.mark_chat_read_outlined,
        _t(context, 'You get the reply', 'يصلك الرد'),
        _t(context, 'Here, under your messages.', 'هنا، أسفل رسائلك.'),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kSpLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(context, 'How it works', 'كيف تعمل؟'),
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, (icon, title, body)) in steps.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: SpPal.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: SpPal.green, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          body,
                          style:
                              SpTypography.labelMd.copyWith(color: SpPal.muted),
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

// ───────────────────────────── Form ─────────────────────────────

class FeedbackForm extends ConsumerStatefulWidget {
  const FeedbackForm({super.key});

  @override
  ConsumerState<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends ConsumerState<FeedbackForm> {
  FeedbackKind _kind = FeedbackKind.complaint;
  final _subject = TextEditingController();
  final _body = TextEditingController();
  String? _orderId;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final subject = _subject.text.trim();
    final body = _body.text.trim();
    if (subject.length < 3) {
      setState(() => _error = _t(context, 'Write a short title.',
          'أدخل عنواناً قصيراً (3 أحرف على الأقل).'));
      return;
    }
    if (body.length < 10) {
      setState(() => _error = _t(context, 'Tell us a bit more.',
          'أضف مزيداً من التفاصيل (10 أحرف على الأقل).'));
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await apiSend('POST', '/feedback',
          token: ref.read(sessionProvider).token,
          body: {
            'kind': _kind.name,
            'subject': subject,
            'body': body,
            if (_kind == FeedbackKind.complaint && _orderId != null)
              'orderId': _orderId,
          });
      _subject.clear();
      _body.clear();
      setState(() => _orderId = null);
      ref.invalidate(myFeedbackProvider);
      if (mounted) {
        spSnack(
            context,
            _t(context, 'Sent. The team will reply here.',
                'تم الإرسال. سيرد عليك الفريق هنا.'));
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.code == 'too_many'
            ? _t(context, 'You sent a lot today. Try tomorrow.',
                'لقد أرسلت عدداً كبيراً من الرسائل اليوم، يرجى المحاولة غداً.')
            : _t(context, 'Not sent. Try again.',
                'تعذّر الإرسال، يرجى المحاولة مرة أخرى.'));
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(sessionProvider).role == SessionRole.customer
        ? ref.watch(myOrdersProvider)
        : const <Order>[];

    Widget label(String s) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            s,
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kSpLine),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14201B16), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(context, 'New message', 'رسالة جديدة'),
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          label(_t(context, 'What is it about?', 'ما نوع رسالتك؟')),
          // Three equal tiles across the form.
          Row(
            children: [
              for (final (i, k) in FeedbackKind.values.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _KindTile(
                    key: Key('feedback-kind-${k.name}'),
                    kind: k,
                    selected: _kind == k,
                    onTap: () => setState(() => _kind = k),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          label(_t(context, 'Title', 'العنوان')),
          TextField(
            key: const Key('feedback-subject'),
            controller: _subject,
            maxLength: 120,
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
            decoration: _input(switch (_kind) {
              FeedbackKind.complaint =>
                _t(context, 'e.g. My order is late', 'مثال: تأخر طلبي'),
              FeedbackKind.suggestion => _t(context,
                  'e.g. Add olive tree seedlings', 'مثال: إضافة أشتال زيتون'),
              FeedbackKind.praise => _t(context, 'e.g. Thanks to the engineer',
                  'مثال: شكراً للمهندس محمود'),
            }),
          ),
          if (_kind == FeedbackKind.complaint && orders.isNotEmpty) ...[
            const SizedBox(height: 14),
            label(
                _t(context, 'Which order? (optional)', 'رقم الطلب (إن وُجد)')),
            DropdownButtonFormField<String?>(
              key: const Key('feedback-order'),
              initialValue: _orderId,
              isExpanded: true,
              decoration: _input(''),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child:
                      Text(_t(context, 'Not about an order', 'لا تتعلق بطلب')),
                ),
                for (final o in orders.take(20))
                  DropdownMenuItem<String?>(
                    value: o.id,
                    child: Text(
                      '#${o.id} · ${MaterialLocalizations.of(context).formatMediumDate(o.createdAt)}',
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _orderId = v),
            ),
          ],
          const SizedBox(height: 14),
          label(_t(context, 'Details', 'التفاصيل')),
          TextField(
            key: const Key('feedback-body'),
            controller: _body,
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.5),
            decoration: _input(
                _t(context, 'Tell us what happened…', 'اشرح ما حدث بالتفصيل…')),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.error_outline, size: 16, color: SpPal.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _error!,
                    style: SpTypography.labelMd.copyWith(color: SpPal.red),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SpInkButton(
            key: const Key('feedback-send'),
            label: _sending
                ? _t(context, 'Sending…', 'جارٍ الإرسال…')
                : _t(context, 'Send to the team', 'إرسال إلى الإدارة'),
            icon: Icons.send,
            expand: true,
            onPressed: _sending ? null : _send,
          ),
        ],
      ),
    );
  }
}

/// One choice of "what is it about": icon over the name.
class _KindTile extends StatelessWidget {
  const _KindTile({
    super.key,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final FeedbackKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return SpPress(
        child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? kind.color.withValues(alpha: 0.1) : SpPal.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? kind.color : kSpLine,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? kind.color
                        : kind.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(kind.icon,
                      size: 21, color: selected ? Colors.white : kind.color),
                ),
                const SizedBox(height: 6),
                Text(
                  kind.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    color: selected ? kind.color : SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (wide)
                  Text(
                    kind.hint(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

// ───────────────────────────── Card ─────────────────────────────

/// One complaint or note with its status and the team's reply. For the
/// admin it also shows who sent it, a reply box and close / reopen.
class FeedbackCard extends ConsumerStatefulWidget {
  const FeedbackCard({super.key, required this.item, this.admin = false});

  final FeedbackItem item;
  final bool admin;

  @override
  ConsumerState<FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends ConsumerState<FeedbackCard> {
  final _reply = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  String? get _token => ref.read(sessionProvider).token;

  void _refresh() {
    ref.invalidate(adminFeedbackProvider);
    ref.invalidate(myFeedbackProvider);
  }

  Future<void> _run(Future<void> Function() call, String failed) async {
    setState(() => _busy = true);
    try {
      await call();
      _refresh();
    } on ApiException {
      if (mounted) spSnack(context, failed);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _sendReply() async {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    await _run(() async {
      await apiSend('POST', '/feedback/${widget.item.id}/reply',
          token: _token, body: {'reply': text});
      _reply.clear();
    }, _t(context, 'Reply not sent.', 'تعذّر إرسال الرد.'));
  }

  Future<void> _setClosed(bool closed) => _run(
        () => apiSend('PATCH', '/feedback/${widget.item.id}',
            token: _token, body: {'closed': closed}),
        _t(context, 'Not saved.', 'تعذّر الحفظ.'),
      );

  Future<void> _delete() => _run(
        () => apiSend('DELETE', '/feedback/${widget.item.id}', token: _token),
        _t(context, 'Not removed.', 'تعذّر الحذف.'),
      );

  String _role(BuildContext c, String? r) => switch (r) {
        'customer' => _t(c, 'Customer', 'عميل'),
        'vendor' => _t(c, 'Company', 'شركة'),
        'expert' => _t(c, 'Engineer', 'مهندس'),
        'courier' => _t(c, 'Courier', 'مندوب توصيل'),
        'admin' => _t(c, 'Admin', 'إدارة'),
        _ => r ?? '',
      };

  @override
  Widget build(BuildContext context) {
    final f = widget.item;
    final (String status, Color statusColor) = f.closed
        ? (
            f.replied
                ? _t(context, 'Answered', 'تم الرد')
                : _t(context, 'Closed', 'مغلقة'),
            SpPal.green
          )
        : f.replied
            ? (_t(context, 'Answered', 'تم الرد'), SpPal.green)
            : (_t(context, 'Waiting for a reply', 'بانتظار الرد'), SpPal.amber);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kSpLine),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F201B16), blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: f.kind.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(f.kind.icon, color: f.kind.color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.subject,
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        f.kind.label(context),
                        _when(context, f.createdAt),
                        if (f.orderId != null)
                          _t(context, 'order #${f.orderId}',
                              'طلب #${f.orderId}'),
                      ].join(' · '),
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: SpTypography.labelMd.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (widget.admin && f.fromName != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 17, color: SpPal.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${f.fromName} · ${_role(context, f.fromRole)}'
                    '${f.fromEmail == null ? '' : ' · ${f.fromEmail}'}',
                    style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            f.body,
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.6),
          ),
          if (f.replied) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SpPal.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: const BorderDirectional(
                  start: BorderSide(color: SpPal.green, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.support_agent,
                          size: 18, color: SpPal.green),
                      const SizedBox(width: 6),
                      Text(
                        _t(context, 'SmartPlant team', 'إدارة سمارت بلانت'),
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      if (f.repliedAt != null)
                        Text(
                          _when(context, f.repliedAt!),
                          style:
                              SpTypography.labelSm.copyWith(color: SpPal.muted),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    f.reply!,
                    style: SpTypography.bodyMd
                        .copyWith(color: SpPal.ink, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
          // Admin: reply (again) and close / reopen.
          if (widget.admin) ...[
            const SizedBox(height: 12),
            if (!f.closed || !f.replied)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: Key('feedback-reply-${f.id}'),
                      controller: _reply,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                      decoration: _input(f.replied
                          ? _t(context, 'Write another reply…',
                              'اكتب رداً جديداً…')
                          : _t(context, 'Write the reply…', 'اكتب الرد…')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SpInkButton(
                    key: Key('feedback-reply-send-${f.id}'),
                    label: _t(context, 'Reply', 'رد'),
                    icon: Icons.reply,
                    onPressed: _busy ? null : _sendReply,
                  ),
                ],
              ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : () => _setClosed(!f.closed),
                  icon: Icon(
                    f.closed ? Icons.lock_open : Icons.check_circle_outline,
                    size: 18,
                  ),
                  label: Text(f.closed
                      ? _t(context, 'Reopen', 'إعادة فتح')
                      : _t(context, 'Close', 'إغلاق')),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: SpPal.red),
                  onPressed: _busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(_t(context, 'Delete', 'حذف')),
                ),
              ],
            ),
          ] else if (!f.replied)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: SpPal.muted),
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(_t(context, 'Take it back', 'سحب')),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Admin ─────────────────────────────

/// Admin panel section: everything people sent, waiting ones first.
class AdminFeedbackSection extends ConsumerStatefulWidget {
  const AdminFeedbackSection({super.key});

  @override
  ConsumerState<AdminFeedbackSection> createState() =>
      _AdminFeedbackSectionState();
}

class _AdminFeedbackSectionState extends ConsumerState<AdminFeedbackSection> {
  // 'open', 'complaint', 'suggestion', 'praise', 'all'
  String _filter = 'open';

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminFeedbackProvider);
    final all = async.value ?? const <FeedbackItem>[];
    final open = all.where((f) => !f.closed).toList();
    final shown = switch (_filter) {
      'open' => open,
      'all' => all,
      _ => all.where((f) => f.kind.name == _filter).toList(),
    };
    int count(FeedbackKind k) => all.where((f) => f.kind == k).length;

    Widget chip(String key, String label) => ChoiceChip(
          key: Key('admin-feedback-$key'),
          label: Text(label),
          selected: _filter == key,
          onSelected: (_) => setState(() => _filter = key),
          selectedColor: SpPal.ink,
          labelStyle: SpTypography.labelMd.copyWith(
            color: _filter == key ? Colors.white : SpPal.ink,
            fontWeight: FontWeight.w700,
          ),
          backgroundColor: SpPal.card,
          side: const BorderSide(color: kSpLine),
          showCheckmark: false,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(
                'open',
                _t(context, 'Open (${open.length})',
                    'المفتوحة (${open.length})')),
            for (final k in FeedbackKind.values)
              chip(k.name, '${k.label(context)} (${count(k)})'),
            chip('all',
                _t(context, 'All (${all.length})', 'الكل (${all.length})')),
          ],
        ),
        const SizedBox(height: 14),
        if (async.isLoading && all.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: SpPal.green),
            ),
          )
        else if (shown.isEmpty)
          Text(
            _filter == 'open'
                ? _t(context, 'Nothing waiting. Well done!',
                    'لا توجد رسائل بانتظار الرد.')
                : _t(context, 'Nothing here.', 'لا يوجد شيء هنا.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        for (final f in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FeedbackCard(key: ValueKey(f.id), item: f, admin: true),
          ),
      ],
    );
  }
}
