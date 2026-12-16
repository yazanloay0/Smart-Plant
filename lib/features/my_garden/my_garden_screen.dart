import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/plant_care.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'my_garden_controller.dart';
import 'garden_side.dart';
import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../auth/presentation/account_gate.dart';

part 'add_plant_dialog.dart';

/// Comfortable gap under the last card on phones; the shell ends the page
/// above its bottom bar.
const double _kBottomSpacing = 24;

class MyGardenScreen extends ConsumerStatefulWidget {
  const MyGardenScreen({super.key});

  @override
  ConsumerState<MyGardenScreen> createState() => _MyGardenScreenState();
}

class _MyGardenScreenState extends ConsumerState<MyGardenScreen> {
  GardenController get _controller => ref.read(gardenProvider.notifier);

  void _showMessage(String message) => spSnack(context, message);

  void _water(GardenPlant p) {
    _controller.water(p.id);
    _showMessage(AppLocalizations.of(context)!
        .plantWatered(p.name, p.waterEveryDays ?? 7));
  }

  Future<void> _addPlant() async {
    final l10n = AppLocalizations.of(context)!;
    final added = await showDialog<_NewPlant>(
      context: context,
      builder: (_) => const _AddPlantDialog(),
    );
    if (!mounted || added == null) return;
    _controller.addPlant(
      name: added.name,
      type: added.type,
      waterEveryDays: added.waterEveryDays,
      light: added.light,
      imageAsset: added.photo,
      note: added.note,
    );
    _showMessage(l10n.gardenAdded);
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
    if (!ref.watch(sessionProvider).signedIn) {
      final ar = Localizations.localeOf(context).languageCode == 'ar';
      return AccountGate(
        icon: Icons.yard_outlined,
        title: ar ? 'حديقتك' : 'Your garden',
        why: ar
            ? 'أنشئ حساباً مجانياً لإضافة نباتاتك بالصور، وتذكيرك بمواعيد ريّها، وحفظ فحوصاتها.'
            : 'Create a free account to add your plants from a photo, get watering reminders and keep their check-ups.',
      );
    }

    return ColoredBox(
      // Garden pages sit on a faint green paper.
      color: const Color(0xFFF0F0E1),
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
                  bottom: c.maxWidth >= 800 ? 40 : _kBottomSpacing,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1480),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: SpTatreezBand.subtle(
                                pattern: SpTatreezPattern.cypress,
                                tint: SpPal.green),
                          ),
                          const SizedBox(height: 12),
                          SpPageHeading(
                            pattern: SpTatreezPattern.cypress,
                            title: l10n.gardenTitle,
                            subtitle: l10n.gardenSubtitle,
                            trailing: const SpLanguageButton(),
                          ),
                          const SizedBox(height: 20),
                          _GardenBody(
                            wide: c.maxWidth >= 1100,
                            hero: _GardenHero(
                              count: plants.length,
                              dueToday: dueToday,
                              onAdd: _addPlant,
                            ),
                            plants: [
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
                                  onWater: _water,
                                ),
                            ],
                            today: GardenTodayCard(onWater: _water),
                            side: const [
                              GardenMonthCard(),
                              SizedBox(height: 16),
                              GardenProductsCard(),
                            ],
                          ),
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
        // As many cards per row as fit: 1 on phones, up to 4 on wide screens.
        final cols = c.maxWidth >= 1150
            ? 4
            : c.maxWidth >= 820
                ? 3
                : c.maxWidth >= 500
                    ? 2
                    : 1;
        final w = (c.maxWidth - (cols - 1) * 14) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (var i = 0; i < plants.length; i++)
              SizedBox(
                width: w,
                child: GardenPhotoCard(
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
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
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

// ───────────────────────────── Planting calendar ─────────────────────────────

/// What to plant this month, with a link to the full calendar.

/// Wide screens: the hero and the plants, with watering, the month and
/// products in a column beside them. Phones: one column.
class _GardenBody extends StatelessWidget {
  const _GardenBody({
    required this.wide,
    required this.hero,
    required this.plants,
    required this.today,
    required this.side,
  });

  final bool wide;
  final Widget hero;
  final List<Widget> plants;
  final Widget today;
  final List<Widget> side;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hero,
          const SizedBox(height: 16),
          today,
          const SizedBox(height: 28),
          ...plants,
          const SizedBox(height: 28),
          ...side,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [hero, const SizedBox(height: 28), ...plants],
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 380,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [today, const SizedBox(height: 16), ...side],
          ),
        ),
      ],
    );
  }
}
