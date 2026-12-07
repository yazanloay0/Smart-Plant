import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_provider.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show debugPrint;
import '../../../core/api/api_client.dart';
import 'experts_controller.dart';

/// Who wrote a message.
enum ChatSender { customer, admin, expert, company }

/// The engineer or the company: the side that answers customers.
bool isStaffSender(ChatSender s) =>
    s == ChatSender.expert || s == ChatSender.company;

class ExpertMessage {
  const ExpertMessage({
    required this.from,
    required this.text,
    required this.sentAt,
    this.senderName,
    this.imageBytes,
    this.imagePath,
  });

  final ChatSender from;
  final String text;
  final DateTime sentAt;

  /// Which admin wrote it (both admins share the admin inbox).
  final String? senderName;

  /// Photo attached to the message (e.g. a sick leaf).
  final Uint8List? imageBytes;

  /// Photo stored on the server ('/uploads/...').
  final String? imagePath;

  bool get hasImage => imageBytes != null || imagePath != null;
}

/// A conversation between the staff side (an engineer, or a company) and
/// either a customer or the admin.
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
    this.companyId,
    this.companyName,
    this.companyLogo,
  });

  final String id;

  /// The engineer's app id ('' for a company thread).
  final String expertId;

  /// Set when the thread is with a company instead of an engineer.
  final String? companyId;
  final String? companyName;
  final String? companyLogo;

  bool get isCompany => companyId != null;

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
        companyId: companyId,
        companyName: companyName,
        companyLogo: companyLogo,
        messages: messages ?? this.messages,
        unreadForExpert: unreadForExpert ?? this.unreadForExpert,
        unreadForOther: unreadForOther ?? this.unreadForOther,
      );
}

class ChatController extends Notifier<List<ChatThread>> {
  int _nextId = 10;

  /// True once the chats came from the server (/chats).
  bool fromServer = false;
  Timer? _poll;

  String? get _token => ref.read(sessionProvider).token;
  bool get _online => fromServer && _token != null;

  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      await ref.read(expertsProvider.notifier).ready();
      final rows = await apiSend('GET', '/chats', token: token) as List;
      fromServer = true;
      state = [for (final r in rows) _fromJson(r as Map<String, dynamic>)];
    } on ApiException catch (e) {
      debugPrint('Chats: using sample chats (${e.code}).');
    }
  }

  ChatThread _fromJson(Map<String, dynamic> j) {
    ChatSender sender(Object? v) =>
        ChatSender.values.where((s) => s.name == v).firstOrNull ??
        ChatSender.customer;
    return ChatThread(
      id: j['id'] as String,
      expertId: j['expertId'] == null
          ? ''
          : ref
              .read(expertsProvider.notifier)
              .appIdFor(j['expertId'] as String),
      companyId: j['companyId'] as String?,
      companyName: j['companyName'] as String?,
      companyLogo: j['companyLogo'] as String?,
      withRole: sender(j['withRole']),
      withName: j['withName'] as String,
      topic: j['topic'] as String?,
      unreadForExpert: (j['unreadForExpert'] as num).toInt(),
      unreadForOther: (j['unreadForOther'] as num).toInt(),
      messages: [
        for (final m in (j['messages'] as List).cast<Map<String, dynamic>>())
          ExpertMessage(
            from: sender(m['from']),
            text: m['body'] as String? ?? '',
            sentAt: DateTime.parse(m['sentAt'] as String).toLocal(),
            senderName:
                m['from'] == 'admin' ? m['senderName'] as String? : null,
            imagePath: m['imagePath'] as String?,
          ),
      ],
    );
  }

  void _put(ChatThread t) {
    final exists = state.any((x) => x.id == t.id);
    state =
        exists ? [for (final x in state) x.id == t.id ? t : x] : [...state, t];
  }

  @override
  List<ChatThread> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) {
        if (next.token == null) {
          fromServer = false;
          state = const [];
          return;
        }
        load();
      }
    });
    // New messages from the other side show up within a few seconds.
    _poll = Timer.periodic(const Duration(seconds: 8), (_) {
      if (_online) load();
    });
    ref.onDispose(() => _poll?.cancel());
    Future.microtask(load);
    // A visitor (not signed in) has nothing yet.
    return <ChatThread>[];
  }

  ChatThread? byId(String id) {
    for (final t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Customer or admin: the conversation with [expertId], made on the server
  /// when it doesn't exist yet. Returns its id (null if the server refused).
  Future<String?> openThreadOnline({
    required String expertId,
    String? topic,
  }) async {
    if (!_online) return null;
    final sid = ref.read(expertsProvider.notifier).serverIdOf(expertId);
    if (sid == null) return null;
    try {
      final t = _fromJson(await apiSend('POST', '/chats',
          token: _token,
          body: {'expertId': sid, 'topic': topic}) as Map<String, dynamic>);
      _put(t);
      return t.id;
    } on ApiException catch (e) {
      debugPrint('Chats: could not open (${e.code}).');
      return null;
    }
  }

  /// Customer or admin: the conversation with company [companyId] (its
  /// server id), made on the server when needed. Null if refused/offline.
  Future<String?> openCompanyThread(String companyId, {String? topic}) async {
    final token = _token;
    if (token == null) return null;
    try {
      final t = _fromJson(await apiSend('POST', '/chats',
              token: token, body: {'companyId': companyId, 'topic': topic})
          as Map<String, dynamic>);
      fromServer = true;
      _put(t);
      return t.id;
    } on ApiException catch (e) {
      debugPrint('Chats: could not open company chat (${e.code}).');
      return null;
    }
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
    if (_online) _sendOnline(threadId, clean, imageBytes);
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
            unreadForExpert:
                isStaffSender(from) ? t.unreadForExpert : t.unreadForExpert + 1,
            unreadForOther:
                isStaffSender(from) ? t.unreadForOther + 1 : t.unreadForOther,
          )
        else
          t,
    ];
  }

  Future<void> _sendOnline(
    String threadId,
    String text,
    Uint8List? imageBytes,
  ) async {
    try {
      final path =
          imageBytes == null ? null : await apiUploadPhoto(_token!, imageBytes);
      _put(_fromJson(await apiSend('POST', '/chats/$threadId/messages',
          token: _token,
          body: {'body': text, 'imagePath': path}) as Map<String, dynamic>));
    } on ApiException catch (e) {
      debugPrint('Chats: message not sent (${e.code}), reloading.');
      await load();
    }
  }

  /// Clears the unread badge for whoever is looking at the thread.
  void markRead(String threadId, ChatSender reader) {
    if (_online) {
      apiSend('POST', '/chats/$threadId/read', token: _token).then((r) {
        _put(_fromJson(r as Map<String, dynamic>));
      }).catchError((Object e) {
        debugPrint('Chats: not marked read ($e).');
      });
    }
    state = [
      for (final t in state)
        if (t.id == threadId)
          isStaffSender(reader)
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
        SessionRole.expert => !t.isCompany && t.expertId == session.expertId,
        // The server sends a company only its own threads.
        SessionRole.vendor => t.isCompany,
        SessionRole.admin => t.withRole == ChatSender.admin,
        SessionRole.customer =>
          t.withRole == ChatSender.customer && t.withName == session.name,
        SessionRole.courier => false,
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
            (session.role == SessionRole.expert ||
                    session.role == SessionRole.vendor
                ? t.unreadForExpert
                : t.unreadForOther),
      );
});

ChatSender senderFor(SessionRole role) => switch (role) {
      SessionRole.admin => ChatSender.admin,
      SessionRole.expert => ChatSender.expert,
      SessionRole.vendor => ChatSender.company,
      _ => ChatSender.customer,
    };
