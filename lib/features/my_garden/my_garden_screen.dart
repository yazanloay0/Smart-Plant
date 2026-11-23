import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/plant_care.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../local_plants/local_plants_data.dart';
import 'garden_plant_screen.dart';
import 'my_garden_controller.dart';

/// Space for the floating bottom nav on phones.
const double _kNavClearance = 130;

class MyGardenScreen extends ConsumerStatefulWidget {
  const MyGardenScreen({super.key});

  @override
  ConsumerState<MyGardenScreen> createState() => _MyGardenScreenState();
}

class _MyGardenScreenState extends ConsumerState<MyGardenScreen> {
  GardenController get _controller => ref.read(gardenProvider.notifier);

  void _showMessage(String message) => spSnack(context, message);

  Future<void> _addPlant() async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final typeController = TextEditingController();
    final everyController = TextEditingController(text: '7');

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _InkDialog(
        icon: Icons.add,
        title: l10n.gardenAddDialogTitle,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _InkField(
              controller: nameController,
              autofocus: true,
              label: l10n.gardenPlantName,
              hint: l10n.gardenPlantNameHint,
              icon: Icons.spa_outlined,
            ),
            const SizedBox(height: 14),
            _InkField(
              controller: typeController,
              label: l10n.gardenPlantType,
              hint: l10n.gardenPlantTypeHint,
              icon: Icons.eco_outlined,
            ),
            const SizedBox(height: 14),
            _InkField(
              controller: everyController,
              label: l10n.gardenWaterEvery,
              hint: '7',
              icon: Icons.water_drop_outlined,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.gardenAddPlant,
        onConfirm: () {
          if (nameController.text.trim().isEmpty) return;
          Navigator.pop(dialogContext, true);
        },
      ),
    );

    if (mounted && result == true) {
      _controller.addPlant(
        name: nameController.text,
        type: typeController.text,
        waterEveryDays: int.tryParse(everyController.text.trim()),
      );
      _showMessage(l10n.gardenAdded);
    }

    nameController.dispose();
    typeController.dispose();
    everyController.dispose();
  }

  void _confirmRemovePlant(String id, String name) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _InkDialog(
        icon: Icons.delete_outline_rounded,
        iconColor: SpPal.red,
        title: l10n.gardenRemoveTitle,
        body: Text(
          l10n.gardenRemoveBody(name),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted, height: 1.6),
        ),
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.gardenRemove,
        confirmColor: SpPal.red,
        onConfirm: () {
          Navigator.pop(dialogContext);
          _controller.removePlant(id);
          _showMessage(l10n.gardenRemoved(name));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: SpPal.paper,
      child: SafeArea(
        bottom: false,
        child: Builder(
          builder: (context) {
            final plants = ref.watch(gardenProvider);
            final dueToday = plants.where((p) {
              final d = p.waterInDays();
              return d != null && d <= 0;
            }).length;

            return LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: c.maxWidth >= 800 ? 40 : _kNavClearance,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: SpTatreezBand.subtle(
                                cell: 2.5, pattern: SpTatreezPattern.cypress),
                          ),
                          const SizedBox(height: 12),
                          SpPageHeading(
                            pattern: SpTatreezPattern.cypress,
                            title: l10n.gardenTitle,
                            subtitle: l10n.gardenSubtitle,
                            trailing: const SpLanguageButton(),
                          ),
                          const SizedBox(height: 20),
                          _GardenHero(
                            count: plants.length,
                            dueToday: dueToday,
                            onAdd: _addPlant,
                          ),
                          const SizedBox(height: 28),
                          SpSectionTitle(
                            title: l10n.gardenMyPlants,
                            icon: Icons.yard_outlined,
                            trailing: SpInkChip(
                              label: l10n.gardenPlantsCount(plants.length),
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (plants.isEmpty)
                            _EmptyGarden(onAdd: _addPlant)
                          else
                            _PlantGrid(
                              plants: plants,
                              onRemove: _confirmRemovePlant,
                              onWater: (p) {
                                _controller.water(p.id);
                                _showMessage(
                                  l10n.plantWatered(
                                    p.name,
                                    p.waterEveryDays ?? 7,
                                  ),
                                );
                              },
                            ),
                          const SizedBox(height: 28),
                          const _LocalPlantsTeaser(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────────── Hero ─────────────────────────────

/// Olive-green embroidered banner with an arch window, the plant count and
/// the add button.
class _GardenHero extends StatelessWidget {
  const _GardenHero({
    required this.count,
    required this.dueToday,
    required this.onAdd,
  });

  final int count;
  final int dueToday;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: spInkCard(
        color: SpPal.green,
        shadow: spHardShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.gardenHeroTitle,
                        style: SpTypography.headlineMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.gardenHeroCount(count),
                        style: SpTypography.bodyMd.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            dueToday > 0
                                ? Icons.water_drop
                                : Icons.water_drop_outlined,
                            size: 15,
                            color: dueToday > 0
                                ? const Color(0xFFF2C9A0)
                                : Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              dueToday > 0
                                  ? l10n.gardenDueToday(dueToday)
                                  : l10n.gardenAllWatered,
                              style: SpTypography.labelMd.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SpInkButton(
                        key: const Key('garden-add'),
                        label: l10n.gardenAddPlant,
                        icon: Icons.add,
                        color: SpPal.card,
                        textColor: SpPal.green,
                        onPressed: onAdd,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Arched window with an olive tree, like the welcome screen.
                SizedBox(
                  width: 92,
                  height: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipPath(
                        clipper: SpArchClipper(),
                        child: Image.asset(
                          'assets/images/olive_2.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: SpPal.stone),
                        ),
                      ),
                      CustomPaint(painter: SpArchBorderPainter()),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const ColoredBox(
            color: SpPal.card,
            child: SpTatreezBand.subtle(
                cell: 2.5, pattern: SpTatreezPattern.cypress),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Plants ─────────────────────────────

class _PlantGrid extends StatelessWidget {
  const _PlantGrid({
    required this.plants,
    required this.onRemove,
    required this.onWater,
  });

  final List<GardenPlant> plants;
  final void Function(String id, String name) onRemove;
  final ValueChanged<GardenPlant> onWater;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final twoCols = c.maxWidth >= 620;
        final w = twoCols ? (c.maxWidth - 14) / 2 : c.maxWidth;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (var i = 0; i < plants.length; i++)
              SizedBox(
                width: w,
                child: _PlantCard(
                  plant: plants[i],
                  onRemove: () => onRemove(plants[i].id, plants[i].name),
                  onWater: () => onWater(plants[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({
    required this.plant,
    required this.onRemove,
    required this.onWater,
  });

  final GardenPlant plant;
  final VoidCallback onRemove;
  final VoidCallback onWater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final water = plant.waterInDays();
    final urgent = water != null && water <= 0;

    return InkWell(
      key: Key('garden-plant-${plant.id}'),
      onTap: () => context.push(AppRoutes.gardenPlant(plant.id)),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: spInkCard(shadow: spHardShadow(context, 3)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Arched photo frame, same as the home screen care cards.
            SizedBox(
              width: 82,
              height: 104,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: SpArchClipper(),
                    child: plant.imageAsset != null
                        ? Image.asset(
                            plant.imageAsset!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _iconFill(),
                          )
                        : _iconFill(),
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
                  Text(
                    plant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      fontSize: 16,
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plant.type ?? l10n.gardenMyPlant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.muted,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: water == null ? null : onWater,
                    borderRadius: BorderRadius.circular(6),
                    child: SpInkChip(
                      icon: Icons.water_drop,
                      iconColor: urgent ? Colors.white : SpPal.green,
                      color: urgent ? SpPal.red : SpPal.stone,
                      textColor: urgent ? Colors.white : SpPal.ink,
                      label: water == null
                          ? l10n.gardenWaterUnset
                          : urgent
                              ? '${waterDueLabel(l10n, water)} · ${l10n.notifWaterNow}'
                              : l10n.gardenWaterIn(water),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.wb_sunny, size: 15, color: SpPal.amber),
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
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.gardenPlantOptions,
              color: SpPal.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Color(0x4D201B16)),
              ),
              icon: const Icon(Icons.more_vert_rounded, color: SpPal.ink),
              onSelected: (value) {
                if (value == 'delete') onRemove();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: SpPal.red,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        l10n.gardenRemovePlant,
                        style: SpTypography.labelLg.copyWith(color: SpPal.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconFill() => ColoredBox(
        color: plant.color,
        child: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Icon(plant.icon, size: 40, color: SpPal.green),
        ),
      );
}

class _EmptyGarden extends StatelessWidget {
  const _EmptyGarden({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SpEmbroideredPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SpIconBadge(icon: Icons.spa_rounded, size: 64),
          const SizedBox(height: 16),
          Text(
            l10n.gardenEmptyTitle,
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.gardenEmptyBody,
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 18),
          SpInkButton(
            label: l10n.gardenAddFirst,
            icon: Icons.add,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Dialog pieces ─────────────────────────────

class _InkDialog extends StatelessWidget {
  const _InkDialog({
    required this.icon,
    required this.title,
    required this.body,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onConfirm,
    this.iconColor = SpPal.green,
    this.confirmColor = SpPal.green,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget body;
  final String cancelLabel;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SpEmbroideredPanel(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SpIconBadge(icon: icon, color: iconColor, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              body,
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SpInkButton(
                      label: cancelLabel,
                      color: SpPal.card,
                      textColor: SpPal.ink,
                      expand: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SpInkButton(
                      label: confirmLabel,
                      color: confirmColor,
                      expand: true,
                      onPressed: onConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InkField extends StatelessWidget {
  const _InkField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.autofocus = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool autofocus;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SpTypography.labelMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: keyboardType,
          textCapitalization: TextCapitalization.words,
          style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            prefixIcon: Icon(icon, size: 20, color: SpPal.green),
            filled: true,
            fillColor: SpPal.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: outline(SpPal.ink, 1.2),
            focusedBorder: outline(SpPal.green, 2),
            border: outline(SpPal.ink, 1.2),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── Local plants ─────────────────────────────

/// "Plants of our land" strip with a link to the planting calendar.
class _LocalPlantsTeaser extends StatelessWidget {
  const _LocalPlantsTeaser();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = DateTime.now().month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: l10n.localTitle,
          icon: Icons.park_outlined,
          trailing: TextButton(
            onPressed: () => context.push(AppRoutes.localPlants),
            child: Text(
              l10n.localSeeAll,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kLocalPlants.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final p = kLocalPlants[i];
              return InkWell(
                onTap: () => context.push(AppRoutes.localPlant(p.id)),
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  width: 104,
                  padding: const EdgeInsets.all(10),
                  decoration: spInkCard(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpIconBadge(icon: p.icon, size: 46),
                      const SizedBox(height: 8),
                      Text(
                        p.name.of(context),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          key: const Key('garden-seasonal'),
          onTap: () => context.push(AppRoutes.seasonal),
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: spInkCard(
              color: SpPal.stone,
              shadow: spHardShadow(context, 3),
            ),
            child: Row(
              children: [
                const SpIconBadge(
                  icon: Icons.calendar_month,
                  color: SpPal.amber,
                  background: SpPal.card,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.seasonTitle,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        kSeasonalCalendar[month - 1].plant.of(context),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: SpPal.ink),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
