import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/edit_profile_screen.dart';
import 'application/chat_controller.dart';
import 'chat_extras.dart';
import 'application/experts_controller.dart';
import 'experts_screen.dart';

/// Name of the other side of [t] for whoever is signed in.
String threadTitle(
  BuildContext context,
  WidgetRef ref,
  ChatThread t,
) {
  final l10n = AppLocalizations.of(context)!;
  final role = ref.read(sessionProvider).role;
  if (role == SessionRole.expert) {
    return t.withRole == ChatSender.admin ? l10n.chatAdmin : t.withName;
  }
  final expert = ref.read(expertsProvider.notifier).byId(t.expertId);
  return expert?.name.of(context) ?? '?';
}

String _time(BuildContext context, DateTime d) {
  final now = DateTime.now();
  final loc = MaterialLocalizations.of(context);
  if (d.year == now.year && d.month == now.month && d.day == now.day) {
    return loc.formatTimeOfDay(TimeOfDay.fromDateTime(d));
  }
  return loc.formatShortDate(d);
}

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final threads = ref.watch(myThreadsProvider);

    return SpSubPage(
      eyebrow: l10n.chatsEyebrow,
      title: l10n.chatsTitle,
      pattern: SpTatreezPattern.flower,
      children: [
        if (threads.isEmpty)
          SpEmptyState(
            icon: Icons.forum_outlined,
            title: l10n.chatsEmptyTitle,
            body: l10n.chatsEmptyBody,
            action: ref.watch(sessionProvider).role == SessionRole.expert
                ? null
                : SpInkButton(
                    label: l10n.expertsSeeAll,
                    icon: Icons.groups_outlined,
                    onPressed: () => context.push(AppRoutes.experts),
                  ),
          )
        else
          ThreadList(threads: threads),
      ],
    );
  }
}

/// Ink card listing conversations; used by the chats page and dashboards.
class ThreadList extends ConsumerWidget {
  const ThreadList({super.key, required this.threads});

  final List<ChatThread> threads;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider).role;

    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, t) in threads.indexed) ...[
            if (i > 0)
              Divider(height: 1, color: SpPal.ink.withValues(alpha: 0.15)),
            _ThreadRow(
              thread: t,
              unread: role == SessionRole.expert
                  ? t.unreadForExpert
                  : t.unreadForOther,
            ),
          ],
        ],
      ),
    );
  }
}

class _ThreadRow extends ConsumerWidget {
  const _ThreadRow({required this.thread, required this.unread});

  final ChatThread thread;
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = threadTitle(context, ref, thread);
    final last = thread.messages.isEmpty ? null : thread.messages.last;
    final initials = title
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.substring(0, 1))
        .join();

    return InkWell(
      key: Key('thread-${thread.id}'),
      onTap: () => context.push(AppRoutes.chat(thread.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: SpPal.green,
              child: Text(
                initials,
                style: SpTypography.labelLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (last != null)
                        Text(
                          _time(context, last.sentAt),
                          style: SpTypography.labelSm.copyWith(
                            color: unread > 0 ? SpPal.red : SpPal.muted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          last == null
                              ? (thread.topic ?? '')
                              : last.text.isEmpty
                                  ? AppLocalizations.of(context)!.chatPhoto
                                  : last.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelMd.copyWith(
                            color: unread > 0 ? SpPal.ink : SpPal.muted,
                            fontWeight:
                                unread > 0 ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (unread > 0)
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: SpPal.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$unread',
                            style: SpTypography.labelSm.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.threadId});

  final String threadId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  ChatSender get _me => senderFor(ref.read(sessionProvider).role);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  void _markRead() {
    if (!mounted) return;
    ref.read(chatProvider.notifier).markRead(widget.threadId, _me);
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _sendPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (file == null) return;
    _send(imageBytes: await file.readAsBytes());
  }

  void _send({Uint8List? imageBytes}) {
    final text = _text.text.trim();
    if (text.isEmpty && imageBytes == null) return;
    ref.read(chatProvider.notifier).send(
          widget.threadId,
          _me,
          text,
          senderName:
              _me == ChatSender.admin ? ref.read(sessionProvider).name : null,
          imageBytes: imageBytes,
        );
    _text.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final thread = ref.watch(chatProvider.select(
      (all) => all.where((t) => t.id == widget.threadId).firstOrNull,
    ));
    final me = _me;

    if (thread == null) {
      return SpSubPage(
        title: l10n.chatsTitle,
        children: [
          SpEmptyState(
              icon: Icons.forum_outlined, title: l10n.chatNoThread, body: ''),
        ],
      );
    }

    final expert = ref.watch(expertsProvider.notifier).byId(thread.expertId);
    final title = threadTitle(context, ref, thread);

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: Column(
          children: [
            const SpTatreezBand.subtle(pattern: SpTatreezPattern.flower),
            // Header: back, avatar, name and specialty.
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => spPopOrHome(context),
                    icon: const Icon(Icons.arrow_back),
                    color: SpPal.ink,
                  ),
                  if (expert != null && me != ChatSender.expert) ...[
                    InkWell(
                      onTap: () => context.push(AppRoutes.expert(expert.id)),
                      child: SpAvatarArch(
                        initials: expert.initials(context),
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.titleMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (expert != null && me != ChatSender.expert)
                          Text(
                            specialtyLabel(l10n, expert.specialty),
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.red,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        else if (thread.topic != null)
                          Text(
                            thread.topic!,
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (expert != null && me == ChatSender.customer)
                    IconButton(
                      key: const Key('chat-rate'),
                      tooltip: l10n.rateExpert,
                      onPressed: () => rateExpert(
                        context,
                        ref,
                        expert.id,
                        expert.name.of(context),
                      ),
                      icon: const Icon(
                        Icons.star_outline_rounded,
                        color: SpPal.amber,
                      ),
                    ),
                  if (expert != null && me != ChatSender.expert)
                    AvailabilityDot(available: expert.available),
                  if (me == ChatSender.expert &&
                      thread.withRole == ChatSender.customer)
                    TextButton.icon(
                      key: const Key('chat-brief'),
                      onPressed: () => showCustomerBrief(context, ref, thread),
                      icon: const Icon(
                        Icons.assignment_outlined,
                        color: SpPal.green,
                        size: 18,
                      ),
                      label: Text(
                        l10n.briefButton,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(
                height: 1,
                thickness: 1.2,
                color: SpPal.ink.withValues(alpha: 0.8)),
            Expanded(
              child: thread.messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          me == ChatSender.expert
                              ? l10n.chatStartExpert
                              : l10n.chatStart,
                          textAlign: TextAlign.center,
                          style:
                              SpTypography.bodyMd.copyWith(color: SpPal.muted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      itemCount: thread.messages.length,
                      itemBuilder: (context, i) => _Bubble(
                        message: thread.messages[i],
                        mine: thread.messages[i].from == me,
                      ),
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: SpPal.card,
                border: Border(
                  top: BorderSide(
                    color: SpPal.ink.withValues(alpha: 0.8),
                    width: 1.2,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    key: const Key('chat-photo'),
                    tooltip: l10n.chatSendPhoto,
                    onPressed: _sendPhoto,
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: SpPal.green,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('chat-input'),
                      controller: _text,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                      decoration: InputDecoration(
                        hintText: l10n.chatHint,
                        hintStyle:
                            SpTypography.bodyMd.copyWith(color: SpPal.muted),
                        filled: true,
                        fillColor: SpPal.paper,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0x4D201B16)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: SpPal.green, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Material(
                    color: SpPal.green,
                    shape: const CircleBorder(
                      side: BorderSide(color: Color(0x4D201B16)),
                    ),
                    child: InkWell(
                      key: const Key('chat-send'),
                      customBorder: const CircleBorder(),
                      onTap: () => _send(),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        // send mirrors automatically in RTL.
                        child: Icon(Icons.send, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});

  final ExpertMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(14);
    const tail = Radius.circular(3);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
              decoration: BoxDecoration(
                color: mine ? SpPal.green : SpPal.card,
                border: Border.all(color: kSpLine),
                borderRadius: BorderRadiusDirectional.only(
                  topStart: r,
                  topEnd: r,
                  bottomStart: mine ? r : tail,
                  bottomEnd: mine ? tail : r,
                ).resolve(Directionality.of(context)),
                boxShadow: spHardShadow(context, 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (message.senderName != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        message.senderName!,
                        style: SpTypography.labelSm.copyWith(
                          color: mine ? Colors.white70 : SpPal.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  if (message.imageBytes != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          message.imageBytes!,
                          width: 240,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  if (message.text.isNotEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        message.text,
                        style: SpTypography.bodyMd.copyWith(
                          color: mine ? Colors.white : SpPal.ink,
                          height: 1.5,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    _time(context, message.sentAt),
                    style: SpTypography.labelSm.copyWith(
                      color: mine ? Colors.white70 : SpPal.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
