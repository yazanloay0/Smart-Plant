import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/plant_care.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../seasonal/seasonal_calendar_screen.dart';
import '../seasonal/seasonal_data.dart';
import '../shell/application/shell_tab_provider.dart';
import '../shell/quick_panels.dart';
import '../store/application/store_controller.dart';
import 'garden_photo.dart';
import 'garden_plant_screen.dart';
import 'my_garden_controller.dart';
import '../../core/widgets/sp_motion.dart';

// The garden page's plant cards (big photo on top) and the cards beside
// them: watering today, this month in the garden, and products for it.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// A plant as a photo card: the photo with its name on it, then when to
/// water, its light and a "watered" button.
class GardenPhotoCard extends StatelessWidget {
  const GardenPhotoCard({
    super.key,
    required this.plant,
    required this.onWater,
    required this.onRemove,
  });

  final GardenPlant plant;
  final VoidCallback onWater;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final water = plant.waterInDays();
    final urgent = water != null && water <= 0;

    return SpPress(
        child: Material(
      color: SpPal.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        key: Key('garden-plant-${plant.id}'),
        onTap: () => context.push(AppRoutes.gardenPlant(plant.id)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: urgent ? SpPal.red : kSpLine, width: urgent ? 1.6 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The photo with the name on a dark fade.
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GardenPlantPhoto(plant: plant, iconSize: 56),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.45, 1],
                          colors: [Color(0x00000000), Color(0xB3000000)],
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 14,
                      end: 14,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plant.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.titleMd.copyWith(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            plant.type ?? l10n.gardenMyPlant,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelMd.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (urgent)
                      PositionedDirectional(
                        top: 10,
                        start: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: SpPal.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.water_drop,
                                  size: 14, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                _t(context, 'Thirsty', 'بحاجة إلى الري'),
                                style: SpTypography.labelSm.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: PopupMenuButton<String>(
                        tooltip: l10n.gardenPlantOptions,
                        color: SpPal.card,
                        icon: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0x66000000),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.more_vert_rounded,
                              color: Colors.white, size: 20),
                        ),
                        onSelected: (v) {
                          if (v == 'delete') onRemove();
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline_rounded,
                                    size: 20, color: SpPal.red),
                                const SizedBox(width: 9),
                                Text(
                                  l10n.gardenRemovePlant,
                                  style: SpTypography.labelLg
                                      .copyWith(color: SpPal.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.water_drop,
                            size: 17, color: urgent ? SpPal.red : SpPal.green),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            water == null
                                ? l10n.gardenWaterUnset
                                : urgent
                                    ? waterDueLabel(l10n, water)
                                    : l10n.gardenWaterIn(water),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelLg.copyWith(
                              color: urgent ? SpPal.red : SpPal.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.wb_sunny,
                            size: 17, color: SpPal.amber),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            plant.light.label(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                SpTypography.labelMd.copyWith(color: SpPal.ink),
                          ),
                        ),
                      ],
                    ),
                    if (water != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: urgent
                            ? FilledButton.icon(
                                key: Key('garden-water-${plant.id}'),
                                onPressed: onWater,
                                style: FilledButton.styleFrom(
                                  backgroundColor: SpPal.green,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.check, size: 18),
                                label: Text(l10n.notifWaterNow),
                              )
                            : OutlinedButton.icon(
                                key: Key('garden-water-${plant.id}'),
                                onPressed: onWater,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: SpPal.green,
                                  side: const BorderSide(color: kSpLine),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.water_drop_outlined,
                                    size: 18),
                                label: Text(l10n.notifWaterNow),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

/// A card beside the plants, with a title row.
class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: spInkCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SpIconBadge(icon: icon, color: color, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// "Watering today": the plants that need water now, each with a button,
/// and "water them all".
class GardenTodayCard extends ConsumerWidget {
  const GardenTodayCard({super.key, required this.onWater});

  final ValueChanged<GardenPlant> onWater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final plants = ref.watch(gardenProvider);
    final due = [
      for (final p in plants)
        if ((p.waterInDays() ?? 1) <= 0) p,
    ];
    final next = [
      for (final p in plants)
        if ((p.waterInDays() ?? 0) > 0) p,
    ]..sort((a, b) => a.waterInDays()!.compareTo(b.waterInDays()!));

    return _SideCard(
      icon: Icons.water_drop,
      color: due.isEmpty ? SpPal.green : SpPal.red,
      title: _t(context, 'Watering today', 'ري اليوم'),
      trailing: due.length > 1
          ? TextButton(
              key: const Key('garden-water-all'),
              onPressed: () {
                for (final p in due) {
                  onWater(p);
                }
              },
              child: Text(_t(context, 'All done', 'تم ري الجميع')),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (due.isEmpty)
            Row(
              children: [
                const Icon(Icons.check_circle, color: SpPal.green, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    plants.isEmpty
                        ? _t(context, 'Add a plant to get reminders.',
                            'أضف نبتة لنذكّرك بموعد ريّها.')
                        : l10n.gardenAllWatered,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                  ),
                ),
              ],
            ),
          for (final p in due)
            _PlantLine(
              plant: p,
              subtitle: waterDueLabel(l10n, p.waterInDays()),
              subtitleColor: SpPal.red,
              action: IconButton.filled(
                tooltip: l10n.notifWaterNow,
                style: IconButton.styleFrom(backgroundColor: SpPal.green),
                onPressed: () => onWater(p),
                icon: const Icon(Icons.check, size: 18),
              ),
            ),
          if (next.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _t(context, 'Next up', 'القادمة'),
              style: SpTypography.labelMd.copyWith(
                color: SpPal.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
            for (final p in next.take(3))
              _PlantLine(
                plant: p,
                subtitle: l10n.gardenWaterIn(p.waterInDays()!),
                subtitleColor: SpPal.muted,
              ),
          ],
        ],
      ),
    );
  }
}

class _PlantLine extends StatelessWidget {
  const _PlantLine({
    required this.plant,
    required this.subtitle,
    required this.subtitleColor,
    this.action,
  });

  final GardenPlant plant;
  final String subtitle;
  final Color subtitleColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(AppRoutes.gardenPlant(plant.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 44,
                height: 44,
                child: GardenPlantPhoto(plant: plant, iconSize: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: SpTypography.labelSm.copyWith(color: subtitleColor),
                  ),
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

/// "This month in the garden": what to plant and the care tip of the month.
class GardenMonthCard extends StatelessWidget {
  const GardenMonthCard({super.key});

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now().month;
    final m = kSeasonalCalendar[month - 1];
    Widget line(IconData icon, Color color, String label, String text) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$label: ',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      TextSpan(text: text),
                    ],
                  ),
                  style: SpTypography.bodyMd.copyWith(
                    color: SpPal.ink,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        );
    return _SideCard(
      icon: Icons.calendar_month,
      color: SpPal.amber,
      title: _t(context, '${monthName(context, month)} in the garden',
          'شهر ${monthName(context, month)} في الحديقة'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(Icons.spa_outlined, SpPal.green, _t(context, 'Plant', 'ازرع'),
              m.plant.of(context)),
          line(Icons.tips_and_updates_outlined, SpPal.amber,
              _t(context, 'Care', 'اعتنِ'), m.care.of(context)),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const Key('garden-month-calendar'),
              onPressed: () => showSeasonal(context),
              icon: const Icon(Icons.event_note_outlined, size: 18),
              label:
                  Text(_t(context, 'The whole year', 'التقويم السنوي كاملاً')),
            ),
          ),
        ],
      ),
    );
  }
}

/// "For your garden": fertilizers and treatments we sell.
class GardenProductsCard extends ConsumerWidget {
  const GardenProductsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved && p.stock > 0 && p.treats.isNotEmpty) p,
    ];
    // Fertilizers first: every garden needs them.
    products.sort((a, b) {
      int rank(StoreProduct p) =>
          p.treats.contains(PlantProblem.nutrients) ? 0 : 1;
      return rank(a).compareTo(rank(b));
    });
    if (products.isEmpty) return const SizedBox.shrink();
    return _SideCard(
      icon: Icons.storefront_outlined,
      color: SpPal.green,
      title: _t(context, 'For your garden', 'لحديقتك من متجرنا'),
      child: Column(
        children: [
          for (final p in products.take(4))
            InkWell(
              key: Key('garden-product-${p.id}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push(AppRoutes.product(p.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: spImage(p.imageAsset, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelLg.copyWith(
                              color: SpPal.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            p.nursery,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm
                                .copyWith(color: SpPal.muted),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₪${p.price.toStringAsFixed(p.price % 1 == 0 ? 0 : 1)}',
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () =>
                  ref.read(shellTabProvider.notifier).go(ShellTab.store),
              child: Text(_t(context, 'More in the store', 'عرض المتجر')),
            ),
          ),
        ],
      ),
    );
  }
}
