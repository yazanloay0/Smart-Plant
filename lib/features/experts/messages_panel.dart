import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'application/chat_controller.dart';
import 'chats_screen.dart';

/// Messages as a quick panel over the current page (from the top bar):
/// the conversations list, and tapping one opens the chat inside the same
/// panel; "back" returns to the list. No page of its own.
Future<void> showMessagesPanel(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final wide = size.width >= 800;
  const panel = SpPanelScope(child: _MessagesPanel());

  if (!wide) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: SpPal.paper,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SizedBox(height: size.height * 0.88, child: panel),
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'messages',
    barrierColor: Colors.black.withValues(alpha: 0.18),
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: 64, end: 20),
          child: Material(
            color: SpPal.paper,
            elevation: 10,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 440,
              height: (MediaQuery.sizeOf(ctx).height * 0.82).clamp(420, 720),
              child: panel,
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -0.03), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
        child: child,
      ),
    ),
  );
}

class _MessagesPanel extends ConsumerStatefulWidget {
  const _MessagesPanel();

  @override
  ConsumerState<_MessagesPanel> createState() => _MessagesPanelState();
}

class _MessagesPanelState extends ConsumerState<_MessagesPanel> {
  /// The conversation open inside the panel; null shows the list.
  String? _open;

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: open != null
          ? ChatScreen(
              key: ValueKey(open),
              threadId: open,
              onBack: () => setState(() => _open = null),
            )
          : _list(context),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final threads = ref.watch(myThreadsProvider);
    final isExpert = ref.watch(sessionProvider).role == SessionRole.expert;

    return Column(
      key: const ValueKey('messages-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 6),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: SpPal.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.forum_outlined,
                    size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.chatsTitle,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                key: const Key('messages-close'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close, color: SpPal.muted),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: SpTatreezBand.subtle(),
        ),
        Expanded(
          child: threads.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SpEmptyState(
                    icon: Icons.forum_outlined,
                    title: l10n.chatsEmptyTitle,
                    body: l10n.chatsEmptyBody,
                    action: isExpert
                        ? null
                        : SpInkButton(
                            label: l10n.expertsSeeAll,
                            icon: Icons.groups_outlined,
                            onPressed: () =>
                                spLeavePanel(context).push(AppRoutes.experts),
                          ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                  child: ThreadList(
                    threads: threads,
                    onOpen: (id) => setState(() => _open = id),
                  ),
                ),
        ),
      ],
    );
  }
}

/// A conversation another part of the dashboard asked to open (e.g. a tap
/// on "latest messages"); the inbox opens it and clears this.
final ValueNotifier<String?> inboxOpenRequest = ValueNotifier(null);

/// A dashboard's messages page: on wide screens the conversations on one
/// side and the open chat beside them; on phones the list, and a tapped
/// conversation opens in its place (back returns to the list), without
/// leaving the dashboard.
class InboxTwoPane extends StatefulWidget {
  const InboxTwoPane({super.key, required this.threads, this.empty});

  final List<ChatThread> threads;

  /// Shown when there are no conversations.
  final Widget? empty;

  @override
  State<InboxTwoPane> createState() => _InboxTwoPaneState();
}

class _InboxTwoPaneState extends State<InboxTwoPane> {
  String? _open;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _takeRequest();
    inboxOpenRequest.addListener(_takeRequest);
  }

  @override
  void dispose() {
    inboxOpenRequest.removeListener(_takeRequest);
    super.dispose();
  }

  void _takeRequest() {
    final id = inboxOpenRequest.value;
    if (id == null) return;
    inboxOpenRequest.value = null;
    if (mounted) setState(() => _open = id);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.threads.isEmpty) return widget.empty ?? const SizedBox.shrink();
    return Consumer(builder: (context, ref, _) {
      final q = _query.trim().toLowerCase();
      final shown = [
        for (final t in widget.threads)
          if (q.isEmpty ||
              threadTitle(context, ref, t).toLowerCase().contains(q) ||
              (t.messages.isNotEmpty &&
                  t.messages.last.text.toLowerCase().contains(q)))
            t,
      ];
      final ar = Localizations.localeOf(context).languageCode == 'ar';

      final search = TextField(
        key: const Key('inbox-search'),
        onChanged: (v) => setState(() => _query = v),
        style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
        decoration: InputDecoration(
          hintText: ar ? 'ابحث في المحادثات…' : 'Search conversations…',
          hintStyle: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          prefixIcon: const Icon(Icons.search, color: SpPal.muted),
          filled: true,
          fillColor: SpPal.card,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kSpLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kSpLine),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: SpPal.green, width: 1.6),
          ),
        ),
      );

      final noMatch = Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          ar ? 'لا توجد محادثة بهذا الاسم.' : 'No conversation matches.',
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
      );

      return LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 900) {
            // Narrow: the open conversation takes the list's place.
            final openId = _open;
            if (openId != null && widget.threads.any((t) => t.id == openId)) {
              return Container(
                height: (MediaQuery.sizeOf(context).height - 220)
                    .clamp(420.0, 900.0),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: SpPal.paper,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: kSpLine),
                ),
                child: ChatScreen(
                  key: ValueKey(openId),
                  threadId: openId,
                  onBack: () => setState(() => _open = null),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.threads.length > 3) ...[
                  search,
                  const SizedBox(height: 12),
                ],
                if (shown.isEmpty)
                  noMatch
                else
                  ThreadList(
                    threads: shown,
                    onOpen: (id) => setState(() => _open = id),
                  ),
              ],
            );
          }
          final open = _open ?? widget.threads.first.id;
          final height =
              (MediaQuery.sizeOf(context).height - 300).clamp(480.0, 900.0);
          return SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 370,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      search,
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: shown.isEmpty
                              ? noMatch
                              : ThreadList(
                                  threads: shown,
                                  selectedId: open,
                                  onOpen: (id) => setState(() => _open = id),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: SpPal.paper,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: kSpLine),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14201B16),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ChatScreen(
                      key: ValueKey(open),
                      threadId: open,
                      embedded: true,
                      onBack: () => setState(() => _open = null),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
