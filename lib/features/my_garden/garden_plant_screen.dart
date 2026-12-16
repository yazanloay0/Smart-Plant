import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/plant_care.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/application/shell_tab_provider.dart';
import 'my_garden_controller.dart';
import 'weekly_plan.dart';
import '../../core/widgets/sp_image.dart';
import 'checkups.dart';

/// "Today", "Tomorrow", "In 3 days" or "2 days late".
String waterDueLabel(AppLocalizations l10n, int? days) {
  if (days == null) return l10n.gardenWaterUnset;
  if (days < 0) return l10n.plantOverdue(-days);
  if (days == 0) return l10n.plantToday;
  if (days == 1) return l10n.plantTomorrow;
  return l10n.plantInDays(days);
}

class GardenPlantScreen extends ConsumerWidget {
  const GardenPlantScreen({super.key, required this.plantId});

  final String plantId;

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SpEmbroideredPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpInkField(
                  controller: text,
                  label: l10n.plantAddNote,
                  hint: l10n.plantNoteHint,
                  icon: Icons.edit_note,
                  autofocus: true,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                SpInkButton(
                  label: l10n.plantAddNote,
                  expand: true,
                  onPressed: () => Navigator.pop(
                    dialogContext,
                    text.text.trim().isNotEmpty,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true) {
      ref
          .read(gardenProvider.notifier)
          .addEvent(plantId, GardenEventKind.note, text.text.trim());
    }
    // The dialog is still closing and its field still listens; dispose after.
    Future<void>.delayed(const Duration(milliseconds: 500), text.dispose);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final garden = ref.watch(gardenProvider);
    final controller = ref.read(gardenProvider.notifier);
    GardenPlant? plant;
    for (final p in garden) {
      if (p.id == plantId) plant = p;
    }

    if (plant == null) {
      return SpSubPage(
        title: l10n.garden,
        children: [
          SpEmptyState(
            icon: Icons.search_off,
            title: l10n.plantNotFound,
            body: '',
          ),
        ],
      );
    }

    final p = plant;
    final days = p.waterInDays();
    final late = days != null && days <= 0;
    final dates = MaterialLocalizations.of(context);

    return SpSubPage(
      eyebrow: (p.type ?? l10n.gardenMyPlant).toUpperCase(),
      title: p.name,
      pattern: SpTatreezPattern.cypress,
      bottomBar: Row(
        children: [
          Expanded(
            child: SpInkButton(
              key: const Key('plant-water'),
              label: l10n.plantWaterNow,
              icon: Icons.water_drop,
              color: late ? SpPal.red : SpPal.green,
              expand: true,
              onPressed: () {
                controller.water(p.id);
                spSnack(
                  context,
                  l10n.plantWatered(p.name, p.waterEveryDays ?? 7),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          SpInkButton(
            label: l10n.plantCheckWithDoctor,
            icon: Icons.document_scanner_outlined,
            color: SpPal.card,
            textColor: SpPal.green,
            onPressed: () {
              ref.read(shellTabProvider.notifier).go(ShellTab.doctor);
              context.go(AppRoutes.home);
            },
          ),
        ],
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: SpArchClipper(),
                    child: p.imageAsset != null
                        ? spImage(p.imageAsset!, fit: BoxFit.cover)
                        : ColoredBox(
                            color: p.color,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 30),
                              child: Icon(p.icon, size: 48, color: SpPal.green),
                            ),
                          ),
                  ),
                  CustomPaint(painter: SpArchBorderPainter()),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Fact(
                    icon: Icons.water_drop,
                    color: late ? SpPal.red : SpPal.green,
                    label: l10n.plantNext,
                    value: waterDueLabel(l10n, days),
                  ),
                  const SizedBox(height: 10),
                  _Fact(
                    icon: Icons.history,
                    color: SpPal.muted,
                    label: l10n.plantLastWatered,
                    value: p.lastWatered == null
                        ? l10n.plantNever
                        : dates.formatMediumDate(p.lastWatered!),
                  ),
                  const SizedBox(height: 10),
                  _Fact(
                    icon: Icons.wb_sunny,
                    color: SpPal.amber,
                    label: l10n.productLight,
                    value: p.light.label(context),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.plantSchedule, icon: Icons.event_repeat),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: spInkCard(shadow: spHardShadow(context, 3)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.plantEvery,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SpQuantityStepper(
                key: const Key('plant-interval'),
                value: p.waterEveryDays ?? 7,
                min: 1,
                onChanged: (v) => controller.setWaterEvery(p.id, v),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.plantDays,
                style: SpTypography.labelLg.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.planTitle, icon: Icons.event_note_outlined),
        const SizedBox(height: 10),
        WeeklyPlanCard(plant: p),
        const SizedBox(height: 22),
        CheckupTimeline(plantId: p.id),
        const SizedBox(height: 24),
        SpSectionTitle(
          title: l10n.plantHistory,
          icon: Icons.list_alt,
          trailing: TextButton.icon(
            onPressed: () => _addNote(context, ref),
            icon: const Icon(Icons.add, color: SpPal.red, size: 18),
            label: Text(
              l10n.plantAddNote,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (p.history.isEmpty)
          Text(
            l10n.plantHistoryEmpty,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          Container(
            decoration: spInkCard(),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, e) in p.history.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: SpPal.ink.withValues(alpha: 0.15),
                    ),
                  _HistoryRow(event: e),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SpIconBadge(icon: icon, color: color, size: 34),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
              Text(
                value,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.event});

  final GardenEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (IconData icon, Color color, String title) = switch (event.kind) {
      GardenEventKind.watered => (
          Icons.water_drop,
          SpPal.green,
          l10n.plantEventWatered
        ),
      GardenEventKind.diagnosis => (
          Icons.document_scanner,
          SpPal.red,
          l10n.plantEventDiagnosis
        ),
      GardenEventKind.note => (
          Icons.edit_note,
          SpPal.amber,
          l10n.plantEventNote
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpIconBadge(icon: icon, color: color, size: 32),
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
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      MaterialLocalizations.of(context)
                          .formatShortDate(event.date),
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
                if (event.text != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    event.text!,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
