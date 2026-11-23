import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_provider.dart';

/// Who wrote a message.
enum ChatSender { customer, admin, expert }

class ExpertMessage {
  const ExpertMessage({
    required this.from,
    required this.text,
    required this.sentAt,
    this.senderName,
    this.imageBytes,
  });

  final ChatSender from;
  final String text;
  final DateTime sentAt;

  /// Which admin wrote it (both admins share the admin inbox).
  final String? senderName;

  /// Photo attached to the message (e.g. a sick leaf).
  final Uint8List? imageBytes;
}

/// A conversation between an expert and either a customer or the admin.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.expertId,
    required this.withRole,
    required this.withName,
    required this.messages,
    this.topic,
    this.unreadForExpert = 0,
    this.unreadForOther = 0,
  });

  final String id;
  final String expertId;

  /// [ChatSender.customer] or [ChatSender.admin].
  final ChatSender withRole;

  /// Display name of the customer (or "Admin").
  final String withName;
  final String? topic;
  final List<ExpertMessage> messages;
  final int unreadForExpert;
  final int unreadForOther;

  DateTime get lastAt =>
      messages.isEmpty ? DateTime(2000) : messages.last.sentAt;

  ChatThread copyWith({
    List<ExpertMessage>? messages,
    int? unreadForExpert,
    int? unreadForOther,
  }) =>
      ChatThread(
        id: id,
        expertId: expertId,
        withRole: withRole,
        withName: withName,
        topic: topic,
        messages: messages ?? this.messages,
        unreadForExpert: unreadForExpert ?? this.unreadForExpert,
        unreadForOther: unreadForOther ?? this.unreadForOther,
      );
}

class ChatController extends Notifier<List<ChatThread>> {
  int _nextId = 10;

  // TODO(data layer): GET /chats and a socket or polling for new messages.
  @override
  List<ChatThread> build() {
    final now = DateTime.now();
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
    return [
      ChatThread(
        id: 't1',
        expertId: 'e1',
        withRole: ChatSender.customer,
        withName: 'Elena Haddad',
        topic: 'Peace Lily',
        unreadForOther: 1,
        messages: [
          ExpertMessage(
            from: ChatSender.customer,
            text:
                'مرحبا باشمهندس، أوراق الـ Peace Lily عندي صار عليها بقع بنية '
                'عالأطراف. شو السبب؟',
            sentAt: ago(180),
          ),
          ExpertMessage(
            from: ChatSender.expert,
            text: 'أهلين! غالباً من الري الزايد أو مي فيها كلور. خلّي التربة '
                'تنشف من فوق قبل ما تسقي، واستعملي مي مقعّدة يوم. ابعتيلي '
                'صورة قريبة للورقة إذا ضلت.',
            sentAt: ago(150),
          ),
        ],
      ),
      ChatThread(
        id: 't2',
        expertId: 'e1',
        withRole: ChatSender.admin,
        withName: 'Admin',
        topic: 'Drip kits',
        unreadForExpert: 1,
        messages: [
          ExpertMessage(
            from: ChatSender.admin,
            text: 'مرحبا باشمهندس محمود، بدنا نضيف أطقم ري بالتنقيط للمتجر. '
                'بتقدر تقترحلنا شو الأنسب للبلكونات؟',
            sentAt: ago(60),
          ),
        ],
      ),
      ChatThread(
        id: 't3',
        expertId: 'e1',
        withRole: ChatSender.customer,
        withName: 'Omar Khaled',
        topic: 'Tomatoes',
        unreadForExpert: 1,
        messages: [
          ExpertMessage(
            from: ChatSender.customer,
            text: 'البندورة بالحاكورة أوراقها صفرا من تحت. بدها سماد؟',
            sentAt: ago(30),
          ),
        ],
      ),
    ];
  }

  ChatThread? byId(String id) {
    for (final t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Finds the thread between [expertId] and the current customer/admin, or
  /// opens a new one.
  String openThread({
    required String expertId,
    required ChatSender withRole,
    required String withName,
    String? topic,
  }) {
    for (final t in state) {
      if (t.expertId == expertId &&
          t.withRole == withRole &&
          t.withName == withName) {
        return t.id;
      }
    }
    final thread = ChatThread(
      id: 't${_nextId++}',
      expertId: expertId,
      withRole: withRole,
      withName: withName,
      topic: topic,
      messages: const [],
    );
    state = [...state, thread];
    return thread.id;
  }

  void send(
    String threadId,
    ChatSender from,
    String text, {
    String? senderName,
    Uint8List? imageBytes,
  }) {
    final clean = text.trim();
    if (clean.isEmpty && imageBytes == null) return;
    state = [
      for (final t in state)
        if (t.id == threadId)
          t.copyWith(
            messages: [
              ...t.messages,
              ExpertMessage(
                from: from,
                text: clean,
                sentAt: DateTime.now(),
                senderName: senderName,
                imageBytes: imageBytes,
              ),
            ],
            unreadForExpert: from == ChatSender.expert
                ? t.unreadForExpert
                : t.unreadForExpert + 1,
            unreadForOther: from == ChatSender.expert
                ? t.unreadForOther + 1
                : t.unreadForOther,
          )
        else
          t,
    ];
  }

  /// Clears the unread badge for whoever is looking at the thread.
  void markRead(String threadId, ChatSender reader) {
    state = [
      for (final t in state)
        if (t.id == threadId)
          reader == ChatSender.expert
              ? t.copyWith(unreadForExpert: 0)
              : t.copyWith(unreadForOther: 0)
        else
          t,
    ];
  }
}

final chatProvider =
    NotifierProvider<ChatController, List<ChatThread>>(ChatController.new);

/// Threads the signed-in person takes part in, newest first.
final myThreadsProvider = Provider<List<ChatThread>>((ref) {
  final session = ref.watch(sessionProvider);
  final all = ref.watch(chatProvider);
  final mine = [
    for (final t in all)
      if (switch (session.role) {
        SessionRole.expert => t.expertId == session.expertId,
        SessionRole.admin => t.withRole == ChatSender.admin,
        SessionRole.customer =>
          t.withRole == ChatSender.customer && t.withName == session.name,
        SessionRole.courier || SessionRole.vendor => false,
      })
        t,
  ]..sort((a, b) => b.lastAt.compareTo(a.lastAt));
  return mine;
});

final myUnreadChatsProvider = Provider<int>((ref) {
  final session = ref.watch(sessionProvider);
  return ref.watch(myThreadsProvider).fold(
        0,
        (sum, t) =>
            sum +
            (session.role == SessionRole.expert
                ? t.unreadForExpert
                : t.unreadForOther),
      );
});

ChatSender senderFor(SessionRole role) => switch (role) {
      SessionRole.admin => ChatSender.admin,
      SessionRole.expert => ChatSender.expert,
      _ => ChatSender.customer,
    };
