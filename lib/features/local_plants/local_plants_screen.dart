import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/plant_care.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../my_garden/my_garden_controller.dart';
import 'local_plants_data.dart';

class LocalPlantsScreen extends StatelessWidget {
  const LocalPlantsScreen({super.key, this.openId});

  /// Plant to show expanded when the page opens.
  final String? openId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SpSubPage(
      eyebrow: l10n.localEyebrow,
      title: l10n.localTitle,
      subtitle: l10n.localSubtitle,
      pattern: SpTatreezPattern.cypress,
      children: [
        for (final p in kLocalPlants)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: LocalPlantCard(plant: p, initiallyExpanded: p.id == openId),
          ),
      ],
    );
  }
}

class LocalPlantCard extends ConsumerWidget {
  const LocalPlantCard({
    super.key,
    required this.plant,
    this.initiallyExpanded = false,
  });

  final LocalPlant plant;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final name = plant.name.of(context);

    Widget section(IconData icon, String title, String body) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: SpPal.red),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: SpTypography.bodyMd.copyWith(
                        color: SpPal.muted,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: SpPal.ink,
          collapsedIconColor: SpPal.ink,
          leading: SizedBox(
            width: 52,
            height: 62,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipPath(
                  clipper: SpArchClipper(),
                  child: plant.imageAsset != null
                      ? Image.asset(plant.imageAsset!, fit: BoxFit.cover)
                      : ColoredBox(
                          color: SpPal.stone,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Icon(plant.icon, color: SpPal.green),
                          ),
                        ),
                ),
                CustomPaint(painter: SpArchBorderPainter()),
              ],
            ),
          ),
          title: Text(
            name,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          subtitle: Text(
            plant.scientific,
            style: SpTypography.labelMd.copyWith(
              color: SpPal.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              plant.about.of(context),
              style: SpTypography.bodyMd.copyWith(
                color: SpPal.ink,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SpInkChip(
                  icon: Icons.wb_sunny,
                  iconColor: SpPal.amber,
                  label: plant.light.label(context),
                ),
                SpInkChip(
                  icon: Icons.water_drop,
                  label: l10n.productWaterEvery(plant.waterEveryDays),
                ),
              ],
            ),
            section(Icons.restaurant, l10n.localUses, plant.uses.of(context)),
            section(
              Icons.yard_outlined,
              l10n.localHowToGrow,
              plant.howToGrow.of(context),
            ),
            section(
              Icons.calendar_month,
              l10n.localPlantSeason,
              plant.season.of(context),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SpInkButton(
                    key: Key('local-add-${plant.id}'),
                    label: l10n.localAddToGarden,
                    icon: Icons.add,
                    expand: true,
                    onPressed: () {
                      ref.read(gardenProvider.notifier).addPlant(
                            name: name,
                            type: plant.scientific,
                            waterEveryDays: plant.waterEveryDays,
                            light: plant.light,
                            imageAsset: plant.imageAsset,
                          );
                      spSnack(context, l10n.localAdded(name));
                    },
                  ),
                ),
                if (plant.storeProductId != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpInkButton(
                      label: l10n.localBuy,
                      icon: Icons.storefront_outlined,
                      color: SpPal.card,
                      textColor: SpPal.green,
                      expand: true,
                      onPressed: () => context.push(
                        AppRoutes.product(plant.storeProductId!),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
