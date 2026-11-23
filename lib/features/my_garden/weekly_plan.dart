import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ai/ai_client.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_rich_reply.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'my_garden_controller.dart';

/// Plans already written this session, by plant id.
class WeeklyPlansController extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => {};

  void save(String plantId, String plan) => state = {...state, plantId: plan};
}

final weeklyPlansProvider =
    NotifierProvider<WeeklyPlansController, Map<String, String>>(
        WeeklyPlansController.new);

/// "This week's plan" for one plant: a day-by-day list written from the
/// plant's schedule, light, notes and check-ups.
class WeeklyPlanCard extends ConsumerStatefulWidget {
  const WeeklyPlanCard({super.key, required this.plant});

  final GardenPlant plant;

  @override
  ConsumerState<WeeklyPlanCard> createState() => _WeeklyPlanCardState();
}

class _WeeklyPlanCardState extends ConsumerState<WeeklyPlanCard> {
  bool _loading = false;
  bool _failed = false;

  Future<void> _make() async {
    final p = widget.plant;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final now = DateTime.now();
    final notes = p.history
        .where((e) => e.kind != GardenEventKind.watered)
        .take(4)
        .map((e) => '- ${e.kind.name}: ${e.text ?? ''}')
        .join('\n');

    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final plan = await askAi([
        'Write this week\'s care plan for one house plant in Palestine '
            '(month ${now.month}).',
        'Plant: ${p.name}${p.type == null ? '' : ' (${p.type})'}.',
        'Light: ${p.light.name}. Water every ${p.waterEveryDays ?? '?'} '
            'days; next watering in ${p.waterInDays(now) ?? '?'} days.',
        if (notes.isNotEmpty) 'Recent notes and check-ups:\n$notes',
        'Format: one line per day from Saturday to Friday, each line '
            '"- Day: task". Short, practical tasks (water, check leaves, '
            'turn the pot, feed, wipe leaves, rest). Include watering on the '
            'right days. No greeting, no emoji, no closing sentence.',
        if (isAr) 'Write it in Arabic with Arabic day names.',
      ].join('\n'));
      ref.read(weeklyPlansProvider.notifier).save(p.id, plan);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = ref.watch(weeklyPlansProvider)[widget.plant.id];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kSpLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan != null) ...[
            SpRichReply(plan),
            const SizedBox(height: 10),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _failed ? l10n.aiServerDown : l10n.planEmpty,
                style: SpTypography.bodyMd.copyWith(
                  color: _failed ? SpPal.red : SpPal.muted,
                  height: 1.5,
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _loading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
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
                        l10n.planLoading,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.muted,
                        ),
                      ),
                    ],
                  )
                : SpInkButton(
                    key: const Key('plant-plan'),
                    label: plan == null ? l10n.planMake : l10n.planRefresh,
                    icon: Icons.event_note_outlined,
                    color: plan == null ? SpPal.green : SpPal.card,
                    textColor: plan == null ? Colors.white : SpPal.green,
                    onPressed: _make,
                  ),
          ),
        ],
      ),
    );
  }
}
