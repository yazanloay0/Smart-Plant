import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_rich_reply.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../experts/application/experts_controller.dart';
import '../experts/experts_widgets.dart';
import '../my_garden/my_garden_controller.dart';
import '../orders/application/orders_controller.dart';
import '../shell/application/shell_tab_provider.dart';
import '../store/application/store_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../store/presentation/widgets/suggested_products.dart';

/// Same chat endpoint as the AI doctor (smartplant_backend/main.py).
const String _kChatUrl = '$kApiBase/chat';

class AssistantMessage {
  const AssistantMessage({
    required this.fromUser,
    required this.text,
    this.expertId,
    this.failed = false,
    this.productIds = const [],
  });

  /// Store products the answer suggests (their ids), shown as cards.
  final List<String> productIds;

  final bool fromUser;
  final String text;

  /// Expert suggested under an AI answer.
  final String? expertId;

  /// The request failed; the UI shows the offline note when [text] is empty.
  final bool failed;
}

class AssistantState {
  const AssistantState({this.messages = const [], this.thinking = false});

  final List<AssistantMessage> messages;
  final bool thinking;
}

class AssistantController extends Notifier<AssistantState> {
  @override
  AssistantState build() => const AssistantState();

  void clear() => state = const AssistantState();

  Future<void> ask(String question, String appContext,
      {String lang = 'ar'}) async {
    final q = question.trim();
    if (q.isEmpty || state.thinking) return;

    final history = [
      for (final m in state.messages)
        if (!m.failed && m.text.trim().isNotEmpty)
          {'role': m.fromUser ? 'user' : 'assistant', 'text': m.text},
    ];

    state = AssistantState(
      messages: [
        ...state.messages,
        AssistantMessage(fromUser: true, text: q),
      ],
      thinking: true,
    );

    final experts = ref.read(visibleExpertsProvider);
    final token = ref.read(sessionProvider).token;
    var tooMany = false;
    try {
      final response = await http
          .post(
            Uri.parse(_kChatUrl),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'message': q,
              'context': appContext,
              'history': history,
              'lang': lang,
            }),
          )
          .timeout(const Duration(seconds: 60));
      tooMany = response.statusCode == 429;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map;
      final reply = body['reply']?.toString();
      final productIds = [
        for (final p in (body['products'] as List? ?? const []))
          if (p is String) p,
      ];
      if (reply == null || reply.trim().isEmpty) throw Exception('empty');

      final expert = suggestExpertFor('$q $reply', experts);
      state = AssistantState(
        messages: [
          ...state.messages,
          AssistantMessage(
            fromUser: false,
            text: reply,
            expertId: expert?.id,
            productIds: productIds,
          ),
        ],
      );
    } catch (e) {
      debugPrint('Assistant error: $e');
      // Offline: still point the user to a human who can help.
      final expert = suggestExpertFor(q, experts) ??
          (experts.where((x) => x.available).isEmpty
              ? null
              : experts.firstWhere((x) => x.available));
      state = AssistantState(
        messages: [
          ...state.messages,
          AssistantMessage(
            fromUser: false,
            text: !tooMany
                ? ''
                : lang == 'ar'
                    ? 'أرسلت أسئلة كثيرة. انتظر قليلاً ثم حاول مرة أخرى.'
                    : 'That was a lot of questions. Wait a little, then try again.',
            failed: true,
            expertId: expert?.id,
          ),
        ],
      );
    }
  }
}

final assistantProvider = NotifierProvider<AssistantController, AssistantState>(
    AssistantController.new);

/// What the assistant knows about the user right now.
String buildAssistantContext(BuildContext context, WidgetRef ref) {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  final tab = ref.read(shellTabProvider);
  final garden = ref.read(gardenProvider);
  final store = ref.read(storeControllerProvider);
  final orders = ref.read(myOrdersProvider);
  final now = DateTime.now();

  final page = switch (tab) {
    ShellTab.store => 'the store',
    ShellTab.garden => 'their garden',
    ShellTab.profile => 'their profile',
    ShellTab.doctor => 'the AI plant doctor',
    _ => 'the home page',
  };

  final plants = garden.map((p) {
    final d = p.waterInDays(now);
    final water = d == null
        ? 'no watering schedule'
        : d < 0
            ? 'watering ${-d} days late'
            : d == 0
                ? 'needs water today'
                : 'water in $d days';
    return '${p.name}${p.type == null ? '' : ' (${p.type})'}: $water, '
        '${p.light.name} light';
  }).join('; ');

  final cart =
      store.cartLines.map((l) => '${l.quantity}x ${l.product.name}').join(', ');
  return [
    'You are helping a SmartPlanet app user in Palestine. '
        'They are on $page.',
    'Their garden: ${plants.isEmpty ? 'empty' : plants}.',
    'Their cart: ${cart.isEmpty ? 'empty' : cart}.',
    'Orders so far: ${orders.length}.',
    'No emoji, no greeting, no closing pleasantries.',
    'Use this to give specific advice (e.g. about a plant in their garden). '
        'Recommend store products by name only when they fit. If the '
        'problem needs a site visit or a specialist, say so and suggest '
        'talking to one of the app\'s engineers or technicians.',
    if (!isAr) 'Answer in English.',
  ].join('\n');
}

/// Floating "Ask AI" button shown on the user tabs.
class AiAskButton extends StatelessWidget {
  const AiAskButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Phones: a round button that doesn't cover the cards.
    if (MediaQuery.sizeOf(context).width < 700) {
      return Tooltip(
        message: l10n.aiAskButton,
        child: Material(
          color: SpPal.red,
          shape: const CircleBorder(),
          elevation: 4,
          shadowColor: Colors.black38,
          child: InkWell(
            key: const Key('ai-ask'),
            customBorder: const CircleBorder(),
            onTap: () => showAiAssistant(context),
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 24),
            ),
          ),
        ),
      );
    }
    return SpInkButton(
      key: const Key('ai-ask'),
      label: l10n.aiAskButton,
      icon: Icons.chat_bubble_outline,
      color: SpPal.red,
      onPressed: () => showAiAssistant(context),
    );
  }
}

Future<void> showAiAssistant(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    constraints: const BoxConstraints(maxWidth: 720),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (_) => const _AssistantSheet(),
  );
}

class _AssistantSheet extends ConsumerStatefulWidget {
  const _AssistantSheet();

  @override
  ConsumerState<_AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<_AssistantSheet> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _ask(String q) async {
    _text.clear();
    final ctx = buildAssistantContext(context, ref);
    final future = ref.read(assistantProvider.notifier).ask(q, ctx,
        lang:
            Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'ar');
    _scrollDown();
    await future;
    _scrollDown();
  }

  void _scrollDown() {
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
    final state = ref.watch(assistantProvider);
    final experts = ref.watch(expertsProvider.notifier);
    final quick = [
      l10n.aiQuickToday,
      l10n.aiQuickYellow,
      l10n.aiQuickWhich,
      l10n.aiQuickGift,
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: math.max(
          MediaQuery.viewInsetsOf(context).bottom,
          MediaQuery.paddingOf(context).bottom,
        ),
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: Column(
          children: [
            const SpTatreezBand.subtle(
                cell: 2.5, pattern: SpTatreezPattern.flower),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  const SpIconBadge(
                    icon: Icons.chat_bubble_outline,
                    color: Colors.white,
                    background: SpPal.red,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aiAskTitle,
                          style: SpTypography.titleMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.messages.isNotEmpty)
                    IconButton(
                      tooltip: l10n.aiClear,
                      onPressed: ref.read(assistantProvider.notifier).clear,
                      icon: const Icon(Icons.refresh, color: SpPal.ink),
                    ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: SpPal.ink),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: SpPal.ink.withValues(alpha: 0.6)),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  if (state.messages.isEmpty) ...[
                    Text(
                      l10n.aiAskIntro,
                      style: SpTypography.bodyMd.copyWith(
                        color: SpPal.muted,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final q in quick)
                          InkWell(
                            onTap: () => _ask(q),
                            borderRadius: BorderRadius.circular(8),
                            child: Ink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: spInkCard(radius: 8, width: 1.2),
                              child: Text(
                                q,
                                style: SpTypography.labelMd.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  for (final m in state.messages) ...[
                    _AssistantBubble(message: m),
                    if (!m.fromUser && m.productIds.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: SuggestedProducts(ids: m.productIds),
                      ),
                    if (!m.fromUser && m.expertId != null)
                      if (experts.byId(m.expertId!) case final Expert e)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: SuggestedExpert(expert: e),
                        ),
                  ],
                  if (state.thinking)
                    Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: SpPal.red,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.aiThinking,
                          style: SpTypography.bodyMd.copyWith(
                            color: SpPal.muted,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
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
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('ai-input'),
                      controller: _text,
                      onSubmitted: _ask,
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                      decoration: InputDecoration(
                        hintText: l10n.aiAskHint,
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
                              const BorderSide(color: SpPal.red, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Material(
                    color: SpPal.red,
                    shape: const CircleBorder(
                      side: BorderSide(color: Color(0x4D201B16)),
                    ),
                    child: InkWell(
                      key: const Key('ai-send'),
                      customBorder: const CircleBorder(),
                      onTap: state.thinking ? null : () => _ask(_text.text),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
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

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = message.fromUser;
    final failed = message.failed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!mine) ...[
            const SpIconBadge(
              icon: Icons.chat_bubble_outline,
              size: 32,
              color: Colors.white,
              background: SpPal.red,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mine
                    ? SpPal.green
                    : (failed ? const Color(0xFFF8E6E3) : SpPal.card),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: failed ? SpPal.red : SpPal.ink,
                  width: 1.3,
                ),
                boxShadow: spHardShadow(context, 2),
              ),
              child: mine || failed
                  ? Text(
                      failed && message.text.isEmpty
                          ? l10n.aiErrorOffline
                          : message.text,
                      style: SpTypography.bodyMd.copyWith(
                        color: mine ? Colors.white : SpPal.red,
                        height: 1.55,
                      ),
                    )
                  : SpRichReply(message.text),
            ),
          ),
        ],
      ),
    );
  }
}
