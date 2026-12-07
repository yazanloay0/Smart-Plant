import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ai/ai_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_rich_reply.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../my_garden/my_garden_controller.dart';
import 'application/chat_controller.dart';
import 'application/expert_reviews.dart';
import 'application/visits_controller.dart';

/// Row of five tappable stars.
class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            key: Key('star-$i'),
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: SpPal.amber,
              size: 34,
            ),
          ),
      ],
    );
  }
}

/// Small read-only stars.
class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 14});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            color: SpPal.amber,
            size: size,
          ),
      ],
    );
  }
}

/// Stars + comment sheet; [onSubmit] gets (stars, text).
Future<void> showReviewSheet(
  BuildContext context, {
  required String title,
  required void Function(int stars, String text) onSubmit,
  int initialStars = 5,
  String initialText = '',
  String? submitLabel,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final text = TextEditingController(text: initialText);
  var stars = initialStars;

  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SpTatreezBand.subtle(cell: 2),
            const SizedBox(height: 14),
            Text(
              title,
              style: SpTypography.titleMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: StarPicker(
                value: stars,
                onChanged: (v) => setSheet(() => stars = v),
              ),
            ),
            const SizedBox(height: 8),
            SpInkField(
              controller: text,
              label: l10n.reviewComment,
              hint: l10n.reviewCommentHint,
              maxLines: 3,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            SpInkButton(
              key: const Key('review-submit'),
              label: submitLabel ?? l10n.reviewSubmit,
              expand: true,
              onPressed: () {
                if (text.text.trim().isEmpty) {
                  spSnack(sheetContext, l10n.reviewNeedText);
                  return;
                }
                Navigator.pop(sheetContext, true);
              },
            ),
          ],
        ),
      ),
    ),
  );
  if (ok == true) onSubmit(stars, text.text.trim());
  // The sheet is still animating closed and its field still listens to
  // the controller, so dispose it once the animation is over.
  Future<void>.delayed(const Duration(milliseconds: 500), text.dispose);
}

/// Customer rates the engineer from the chat.
Future<void> rateExpert(
  BuildContext context,
  WidgetRef ref,
  String expertId,
  String expertName,
) {
  final l10n = AppLocalizations.of(context)!;
  return showReviewSheet(
    context,
    title: l10n.rateExpertTitle(expertName),
    onSubmit: (stars, text) {
      ref.read(expertReviewsProvider.notifier).add(
            ExpertReview(
              expertId: expertId,
              author: ref.read(sessionProvider).name,
              stars: stars,
              text: text,
              date: DateTime.now(),
              isNew: true,
            ),
          );
      spSnack(context, l10n.reviewThanks);
    },
  );
}

/// The engineer asks for a short brief about the customer before replying:
/// their plants, past check-ups, the conversation and booked visits.
Future<void> showCustomerBrief(
  BuildContext context,
  WidgetRef ref,
  ChatThread thread,
) {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  final lines = <String>[
    'Customer: ${thread.withName}.',
  ];

  // Garden data is only on this device for the demo customer.
  if (thread.withName == 'Elena Haddad') {
    for (final p in ref.read(gardenProvider)) {
      final events = p.history
          .where((e) => e.kind != GardenEventKind.watered)
          .take(3)
          .map((e) => '${e.kind.name}: ${e.text ?? ''}')
          .join('; ');
      lines.add(
        'Plant ${p.name}${p.type == null ? '' : ' (${p.type})'}, '
        'water every ${p.waterEveryDays ?? '?'} days, '
        'next watering in ${p.waterInDays() ?? '?'} days'
        '${events.isEmpty ? '' : ', history: $events'}.',
      );
    }
  }
  for (final v in ref.read(visitsProvider)) {
    if (v.customerName == thread.withName) {
      lines.add(
        'Visit ${v.status.name} on ${v.day.toIso8601String().substring(0, 10)} '
        '${v.slot} in ${v.address.city}: ${v.note}',
      );
    }
  }
  final recent = thread.messages.length > 12
      ? thread.messages.sublist(thread.messages.length - 12)
      : thread.messages;
  for (final m in recent) {
    lines.add(
      '${m.from == ChatSender.expert ? 'Engineer' : 'Customer'}: '
      '${m.text}${m.imageBytes != null ? ' [sent a photo]' : ''}',
    );
  }

  final prompt = [
    'You are preparing a brief for an agricultural engineer before he '
        'replies to a customer. Using only the facts below, write at most 6 '
        'short bullet points: the plants, the problem described, earlier '
        'check-ups, anything urgent, and what to ask or check next. '
        'No greeting, no closing line.',
    if (isAr) 'Write it in Arabic.',
    '',
    ...lines,
  ].join('\n');

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
        ),
        child: _BriefBody(title: thread.withName, prompt: prompt),
      ),
    ),
  );
}

class _BriefBody extends StatefulWidget {
  const _BriefBody({required this.title, required this.prompt});

  final String title;
  final String prompt;

  @override
  State<_BriefBody> createState() => _BriefBodyState();
}

class _BriefBodyState extends State<_BriefBody> {
  late final Future<String> _reply = askAi(widget.prompt);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        const SpTatreezBand.subtle(cell: 2),
        const SizedBox(height: 14),
        Text(
          l10n.briefTitle(widget.title),
          style: SpTypography.titleMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<String>(
          future: _reply,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: SpPal.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.briefLoading,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                  ),
                ],
              );
            }
            if (snap.hasError) {
              return Text(
                l10n.aiServerDown,
                style: SpTypography.bodyMd.copyWith(color: SpPal.red),
              );
            }
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: spInkCard(radius: 10, width: 1.2),
              child: SpRichReply(snap.data!),
            );
          },
        ),
      ],
    );
  }
}
