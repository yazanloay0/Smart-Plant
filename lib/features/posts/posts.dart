import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../experts/application/experts_controller.dart';
import 'dart:typed_data';
import '../../core/widgets/sp_auto_grid.dart';
import '../auth/presentation/account_gate.dart';

// Posts: companies and engineers share updates (text and a photo) that
// customers see on the home page and on each company's page.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

class Post {
  const Post({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.authorName,
    required this.isCompany,
    this.imageUrl,
    this.companyId,
    this.logo,
    this.specialty,
    this.likes = 0,
    this.comments = 0,
    this.likedByMe = false,
    this.authorUserId,
    this.authorPhoto,
  });

  /// Engineer posts: the engineer's users.id (their page) and photo.
  final String? authorUserId;
  final String? authorPhoto;

  final int likes;
  final int comments;
  final bool likedByMe;

  final String id;
  final String body;
  final String? imageUrl;
  final DateTime createdAt;
  final String authorName;
  final bool isCompany;

  /// Set for company posts: its page and logo.
  final String? companyId;
  final String? logo;

  /// Set for engineer posts.
  final String? specialty;

  factory Post.fromJson(Map<String, dynamic> j) {
    final a = j['author'] as Map<String, dynamic>;
    return Post(
      id: j['id'] as String,
      body: j['body'] as String,
      imageUrl: j['imageUrl'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      authorName: a['name'] as String? ?? '',
      isCompany: a['kind'] == 'company',
      companyId: a['companyId'] as String?,
      logo: a['logo'] as String?,
      specialty: a['specialty'] as String?,
      likes: (j['likes'] as num?)?.toInt() ?? 0,
      comments: (j['comments'] as num?)?.toInt() ?? 0,
      likedByMe: j['likedByMe'] as bool? ?? false,
      authorUserId: a['userId'] as String?,
      authorPhoto: a['photo'] as String?,
    );
  }
}

Future<List<Post>> _fetch(String path, [String? token]) async {
  try {
    final rows = await apiSend('GET', path, token: token) as List;
    return [
      for (final r in rows.cast<Map<String, dynamic>>()) Post.fromJson(r)
    ];
  } on ApiException {
    return const [];
  }
}

/// The latest posts from everyone (home page). Sent with the token so each
/// post says whether this user liked it.
final feedProvider = FutureProvider<List<Post>>(
    (ref) => _fetch('/posts', ref.watch(sessionProvider).token));

/// One company's posts (its page).
final companyPostsProvider = FutureProvider.family<List<Post>, String>(
    (ref, id) =>
        _fetch('/posts?company=$id', ref.watch(sessionProvider).token));

/// One engineer's posts (their page), by their users.id on the server.
final expertPostsProvider = FutureProvider.family<List<Post>, String>(
    (ref, userId) =>
        _fetch('/posts?author=$userId', ref.watch(sessionProvider).token));

/// The signed-in company's or engineer's own posts.
final myPostsProvider = FutureProvider<List<Post>>((ref) {
  final token = ref.watch(sessionProvider).token;
  return token == null
      ? Future.value(const [])
      : _fetch('/posts?mine=1', token);
});

void refreshPosts(WidgetRef ref) {
  ref.invalidate(feedProvider);
  ref.invalidate(myPostsProvider);
  ref.invalidate(companyPostsProvider);
  ref.invalidate(expertPostsProvider);
}

String _ago(BuildContext context, DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return _t(context, 'now', 'الآن');
  if (d.inHours < 1) {
    return _t(context, '${d.inMinutes} min', 'منذ ${d.inMinutes} دقيقة');
  }
  if (d.inDays < 1) {
    return _t(context, '${d.inHours} h', 'منذ ${d.inHours} ساعة');
  }
  if (d.inDays < 7) return _t(context, '${d.inDays} d', 'منذ ${d.inDays} يوم');
  return MaterialLocalizations.of(context).formatMediumDate(t);
}

/// One post: who (logo or engineer badge), when, the text, the photo, and
/// under it likes and comments. Tapping a company's name opens its page.
class PostCard extends ConsumerStatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    this.onDelete,
    this.openComments = false,
  });

  final Post post;

  /// Shown for the author's own posts.
  final VoidCallback? onDelete;

  /// Start with the comments open.
  final bool openComments;

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  late bool _liked = widget.post.likedByMe;
  late int _likes = widget.post.likes;
  late int _comments = widget.post.comments;
  late bool _showComments = widget.openComments;
  bool _liking = false;

  @override
  void didUpdateWidget(PostCard old) {
    super.didUpdateWidget(old);
    if (old.post != widget.post) {
      _liked = widget.post.likedByMe;
      _likes = widget.post.likes;
      _comments = widget.post.comments;
    }
  }

  String? _tokenOrAsk() {
    final token = ref.read(sessionProvider).token;
    if (token == null) {
      showAccountSheet(context,
          why: _t(context, 'Sign in to like and comment.',
              'سجّل الدخول أو أنشئ حساباً للإعجاب والتعليق.'));
    }
    return token;
  }

  Future<void> _toggleLike() async {
    final token = _tokenOrAsk();
    if (token == null || _liking) return;
    // Show it at once; the server's answer settles the count.
    setState(() {
      _liking = true;
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    try {
      final r =
          await apiSend('POST', '/posts/${widget.post.id}/like', token: token)
              as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          _liked = r['liked'] as bool;
          _likes = (r['likes'] as num).toInt();
        });
      }
    } on ApiException {
      if (mounted) {
        setState(() {
          _liked = !_liked;
          _likes += _liked ? 1 : -1;
        });
      }
    }
    if (mounted) setState(() => _liking = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final author = Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: p.isCompany ? Colors.white : SpPal.indigo,
            shape: BoxShape.circle,
            border: Border.all(color: kSpLine),
          ),
          clipBehavior: Clip.antiAlias,
          child: p.isCompany && p.logo != null
              ? spImage(p.logo!, fit: BoxFit.cover)
              : !p.isCompany && p.authorPhoto != null
                  ? spImage(p.authorPhoto!, fit: BoxFit.cover)
                  : Icon(
                      p.isCompany
                          ? Icons.storefront_outlined
                          : Icons.engineering,
                      color: p.isCompany ? SpPal.green : Colors.white,
                      size: 22,
                    ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                [
                  p.isCompany
                      ? _t(context, 'Company', 'شركة')
                      : (p.specialty ?? _t(context, 'Engineer', 'مهندس زراعي')),
                  _ago(context, p.createdAt),
                ].join(' · '),
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
        if (widget.onDelete != null)
          IconButton(
            tooltip: _t(context, 'Delete', 'حذف'),
            onPressed: widget.onDelete,
            icon: const Icon(Icons.delete_outline, color: SpPal.red),
          ),
      ],
    );

    return Container(
      decoration: spInkCard(radius: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 6, 8),
            child: p.isCompany && p.companyId != null
                ? InkWell(
                    onTap: () => context.push(AppRoutes.company(p.companyId!)),
                    borderRadius: BorderRadius.circular(30),
                    child: author,
                  )
                : !p.isCompany && p.authorUserId != null
                    ? InkWell(
                        key: Key('post-expert-${p.id}'),
                        onTap: () => context.push(AppRoutes.expert(ref
                            .read(expertsProvider.notifier)
                            .appIdFor(p.authorUserId!))),
                        borderRadius: BorderRadius.circular(30),
                        child: author,
                      )
                    : author,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Text(
              p.body,
              style:
                  SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.55),
            ),
          ),
          if (p.imageUrl != null)
            // 4:3 on phones, never taller than 380 on wide screens; the
            // whole photo stays visible on the stone backdrop.
            LayoutBuilder(
              builder: (context, c) => SizedBox(
                height: (c.maxWidth * 3 / 4).clamp(0, 380).toDouble(),
                child: GestureDetector(
                  onDoubleTap: _liked ? null : _toggleLike,
                  child: ColoredBox(
                    color: SpPal.stone,
                    child: spImage(p.imageUrl!,
                        fit: c.maxWidth * 3 / 4 > 380
                            ? BoxFit.contain
                            : BoxFit.cover),
                  ),
                ),
              ),
            ),
          // Counts, then the two buttons.
          if (_likes > 0 || _comments > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: [
                  if (_likes > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: SpPal.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite,
                          size: 11, color: Colors.white),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$_likes',
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ],
                  const Spacer(),
                  if (_comments > 0)
                    InkWell(
                      onTap: () =>
                          setState(() => _showComments = !_showComments),
                      child: Text(
                        _t(context, '$_comments comments',
                            '$_comments ${_comments == 1 ? 'تعليق' : 'تعليقات'}'),
                        style:
                            SpTypography.labelMd.copyWith(color: SpPal.muted),
                      ),
                    ),
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Divider(height: 1, color: kSpLine),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    key: Key('post-like-${p.id}'),
                    icon: _liked ? Icons.favorite : Icons.favorite_border,
                    label: _liked
                        ? _t(context, 'Liked', 'أعجبني')
                        : _t(context, 'Like', 'أعجبني'),
                    color: _liked ? SpPal.red : SpPal.muted,
                    onTap: _toggleLike,
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    key: Key('post-comment-${p.id}'),
                    icon: Icons.chat_bubble_outline,
                    label: _t(context, 'Comment', 'تعليق'),
                    color: _showComments ? SpPal.green : SpPal.muted,
                    onTap: () => setState(() => _showComments = !_showComments),
                  ),
                ),
              ],
            ),
          ),
          if (_showComments)
            _Comments(
              postId: p.id,
              onCount: (n) {
                if (mounted && n != _comments) setState(() => _comments = n);
              },
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: SpTypography.labelLg.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PostComment {
  const PostComment({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.authorName,
    required this.role,
    required this.canDelete,
    this.logo,
  });

  final String id;
  final String body;
  final DateTime createdAt;
  final String authorName;
  final String role;
  final String? logo;
  final bool canDelete;

  factory PostComment.fromJson(Map<String, dynamic> j) {
    final a = j['author'] as Map<String, dynamic>;
    return PostComment(
      id: j['id'] as String,
      body: j['body'] as String,
      createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      authorName: a['name'] as String? ?? '',
      role: a['role'] as String? ?? 'customer',
      logo: a['logo'] as String?,
      canDelete: j['canDelete'] as bool? ?? false,
    );
  }
}

/// The comments under a post and a box to add one.
class _Comments extends ConsumerStatefulWidget {
  const _Comments({required this.postId, required this.onCount});

  final String postId;
  final ValueChanged<int> onCount;

  @override
  ConsumerState<_Comments> createState() => _CommentsState();
}

class _CommentsState extends ConsumerState<_Comments> {
  final _text = TextEditingController();
  List<PostComment>? _list;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? get _token => ref.read(sessionProvider).token;

  Future<void> _load() async {
    try {
      final rows = await apiSend('GET', '/posts/${widget.postId}/comments',
          token: _token) as List;
      if (!mounted) return;
      setState(() => _list = [
            for (final r in rows.cast<Map<String, dynamic>>())
              PostComment.fromJson(r)
          ]);
      widget.onCount(_list!.length);
    } on ApiException {
      if (mounted) setState(() => _list = const []);
    }
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    final token = _token;
    if (body.isEmpty || _sending) return;
    if (token == null) {
      showAccountSheet(context,
          why: _t(context, 'Sign in to comment.',
              'سجّل الدخول أو أنشئ حساباً للتعليق.'));
      return;
    }
    setState(() => _sending = true);
    try {
      final j = await apiSend('POST', '/posts/${widget.postId}/comments',
          token: token, body: {'body': body}) as Map<String, dynamic>;
      if (!mounted) return;
      _text.clear();
      setState(() => _list = [...?_list, PostComment.fromJson(j)]);
      widget.onCount(_list!.length);
    } on ApiException {
      if (mounted) {
        spSnack(context, _t(context, 'Not sent.', 'تعذّر إرسال التعليق.'));
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _delete(PostComment c) async {
    try {
      await apiSend('DELETE', '/posts/${widget.postId}/comments/${c.id}',
          token: _token);
      if (!mounted) return;
      setState(() => _list = [
            for (final x in _list!)
              if (x.id != c.id) x
          ]);
      widget.onCount(_list!.length);
    } on ApiException {
      if (mounted) spSnack(context, _t(context, 'Not deleted.', 'تعذّر الحذف.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    final signedIn = ref.watch(sessionProvider).token != null;
    return Container(
      color: SpPal.stone.withValues(alpha: 0.45),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: SpPal.green),
                ),
              ),
            )
          else if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _t(context, 'Be the first to comment.', 'كن أول من يعلّق.'),
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
            )
          else
            for (final c in list) _CommentBubble(c: c, onDelete: _delete),
          if (signedIn)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: Key('comment-field-${widget.postId}'),
                    controller: _text,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                    decoration: InputDecoration(
                      counterText: '',
                      isDense: true,
                      hintText: _t(context, 'Write a comment…', 'اكتب تعليقاً…'),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: kSpLine),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: kSpLine),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: SpPal.green),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  key: Key('comment-send-${widget.postId}'),
                  onPressed: _sending ? null : _send,
                  style: IconButton.styleFrom(backgroundColor: SpPal.green),
                  icon: const Icon(Icons.send, size: 18, color: Colors.white),
                ),
              ],
            )
          else
            TextButton.icon(
              onPressed: () => showAccountSheet(context,
                  why: _t(context, 'Sign in to comment.',
                      'سجّل الدخول أو أنشئ حساباً للتعليق.')),
              icon: const Icon(Icons.login, size: 18),
              label: Text(
                _t(context, 'Sign in to comment.', 'سجّل الدخول للتعليق.'),
                style: SpTypography.labelMd.copyWith(color: SpPal.green),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentBubble extends StatelessWidget {
  const _CommentBubble({required this.c, required this.onDelete});

  final PostComment c;
  final ValueChanged<PostComment> onDelete;

  @override
  Widget build(BuildContext context) {
    final staff = c.role == 'vendor' || c.role == 'expert';
    final initial = c.authorName.trim().isEmpty ? '?' : c.authorName.trim()[0];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: staff ? Colors.white : SpPal.green,
              shape: BoxShape.circle,
              border: Border.all(color: kSpLine),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: c.logo != null
                ? spImage(c.logo!, fit: BoxFit.cover)
                : c.role == 'expert'
                    ? const Icon(Icons.engineering,
                        size: 18, color: SpPal.indigo)
                    : Text(
                        initial.toUpperCase(),
                        style: SpTypography.labelMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kSpLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          c.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (staff) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified,
                            size: 14, color: SpPal.green),
                      ],
                      const SizedBox(width: 6),
                      Text(
                        _ago(context, c.createdAt),
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    c.body,
                    style: SpTypography.bodyMd
                        .copyWith(color: SpPal.ink, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          if (c.canDelete)
            IconButton(
              tooltip: _t(context, 'Delete', 'حذف'),
              visualDensity: VisualDensity.compact,
              onPressed: () => onDelete(c),
              icon: const Icon(Icons.close, size: 16, color: SpPal.muted),
            ),
        ],
      ),
    );
  }
}

/// "Write a post": text and an optional photo. For companies and engineers.
class PostComposer extends ConsumerStatefulWidget {
  const PostComposer({super.key});

  @override
  ConsumerState<PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends ConsumerState<PostComposer> {
  final _text = TextEditingController();
  List<int>? _photo;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    final token = ref.read(sessionProvider).token;
    if (body.length < 2) {
      spSnack(context, _t(context, 'Write something first.', 'اكتب شيئاً أولاً.'));
      return;
    }
    if (token == null) return;
    setState(() => _sending = true);
    try {
      final imageUrl =
          _photo == null ? null : await apiUploadPhoto(token, _photo!);
      await apiSend('POST', '/posts', token: token, body: {
        'body': body,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });
      if (!mounted) return;
      _text.clear();
      setState(() {
        _photo = null;
        _sending = false;
      });
      refreshPosts(ref);
      spSnack(context, _t(context, 'Posted.', 'تم نشر المنشور.'));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      spSnack(
        context,
        e.code == 'not_approved'
            ? _t(context, 'Wait for the admin to approve your company.',
                'انتظر موافقة الإدارة على شركتك.')
            : _t(context, 'Not posted, try again.', 'تعذّر النشر، يرجى المحاولة مرة أخرى.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _t(context, 'New post', 'منشور جديد'),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          SpInkField(
            key: const Key('post-text'),
            controller: _text,
            label:
                _t(context, 'What would you like to share?', 'ماذا تريد أن تشارك؟'),
            hint: _t(context, 'New stock, an offer, a farming tip...',
                'وصول بضاعة جديدة، عرض، نصيحة زراعية...'),
            maxLines: 4,
          ),
          if (_photo != null) ...[
            const SizedBox(height: 10),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    Uint8List.fromList(_photo!),
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => setState(() => _photo = null),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                key: const Key('post-photo'),
                onPressed: _sending ? null : _pick,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(_t(context, 'Photo', 'صورة')),
                style: TextButton.styleFrom(foregroundColor: SpPal.green),
              ),
              const Spacer(),
              SpInkButton(
                key: const Key('post-send'),
                label: _sending
                    ? _t(context, 'Posting…', 'جارٍ النشر…')
                    : _t(context, 'Post', 'نشر'),
                icon: Icons.send,
                onPressed: _sending ? null : _send,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The composer and the author's own posts (company and engineer dashboards).
class MyPostsSection extends ConsumerWidget {
  const MyPostsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(myPostsProvider).value ?? const <Post>[];
    final token = ref.watch(sessionProvider).token;
    final intro = Text(
      _t(context,
          'Your posts show to customers on the home page and on your page.',
          'تظهر منشوراتك للعملاء في الصفحة الرئيسية وفي صفحتك.'),
      style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
    );
    final list = posts.isEmpty
        ? Text(
            _t(context, 'No posts yet.', 'لا توجد منشورات بعد.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        : SpAutoGrid(
            minTile: 460,
            maxColumns: 2,
            children: [
              for (final p in posts)
                PostCard(
                  post: p,
                  onDelete: () async {
                    try {
                      await apiSend('DELETE', '/posts/${p.id}', token: token);
                      refreshPosts(ref);
                    } on ApiException {
                      if (context.mounted) {
                        spSnack(
                            context, _t(context, 'Not deleted.', 'تعذّر الحذف.'));
                      }
                    }
                  },
                ),
            ],
          );
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 1100) {
          // Wide: write on the side, the posts fill the rest.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [intro, const SizedBox(height: 12), const PostComposer()],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(child: list),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            intro,
            const SizedBox(height: 12),
            const PostComposer(),
            const SizedBox(height: 16),
            list,
          ],
        );
      },
    );
  }
}

/// Every recent post, as a page (opened as a panel from the home page).
class FeedPage extends ConsumerWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(feedProvider).value ?? const <Post>[];
    return SpSubPage(
      title: _t(context, 'Posts', 'المنشورات'),
      children: [
        if (posts.isEmpty)
          Text(_t(context, 'No posts yet.', 'لا توجد منشورات بعد.'),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted)),
        for (final p in posts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PostCard(post: p),
          ),
      ],
    );
  }
}
