import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/counts.dart';
import '../../core/api/api_client.dart';
import '../../core/models/plant_care.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../my_garden/my_garden_controller.dart';
import '../orders/application/order_errors.dart';

/// One guess of which plant is in the photo (from POST /doctor).
class PlantGuess {
  const PlantGuess({
    required this.name,
    required this.probability,
    required this.commonNames,
    this.description,
    this.waterEveryDays,
    this.light,
    this.wateringTip,
    this.lightTip,
  });

  /// Scientific name.
  final String name;
  final double probability;
  final List<String> commonNames;
  final String? description;
  final int? waterEveryDays;
  final PlantLight? light;
  final String? wateringTip;
  final String? lightTip;

  /// What we call it: the first common name, else the scientific name.
  String get title {
    if (commonNames.isEmpty) return name;
    final s = commonNames.first;
    return s.isEmpty ? name : s[0].toUpperCase() + s.substring(1);
  }

  factory PlantGuess.fromJson(Map<String, dynamic> j) => PlantGuess(
        name: j['name'] as String,
        probability: (j['probability'] as num?)?.toDouble() ?? 0,
        commonNames: (j['commonNames'] as List? ?? const []).cast<String>(),
        description: j['description'] as String?,
        waterEveryDays: (j['waterEveryDays'] as num?)?.toInt(),
        light: PlantLight.values.where((l) => l.name == j['light']).firstOrNull,
        wateringTip: j['wateringTip'] as String?,
        lightTip: j['lightTip'] as String?,
      );
}

class PlantIdCard extends ConsumerStatefulWidget {
  const PlantIdCard({super.key, required this.guesses, this.photo});

  final List<PlantGuess> guesses;
  final Uint8List? photo;

  @override
  ConsumerState<PlantIdCard> createState() => _PlantIdCardState();
}

class _PlantIdCardState extends ConsumerState<PlantIdCard> {
  int _chosen = 0;
  bool _adding = false;
  bool _added = false;

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';

  Future<void> _add(PlantGuess g) async {
    setState(() => _adding = true);
    final token = ref.read(sessionProvider).token;
    String? imagePath;
    if (token != null && widget.photo != null) {
      try {
        imagePath = await apiUploadPhoto(token, widget.photo!);
      } on ApiException {
        imagePath = null; // still added, without the photo
      }
    }
    final error = await ref.read(gardenProvider.notifier).addPlant(
          name: g.title,
          type: g.name,
          waterEveryDays: g.waterEveryDays ?? 7,
          light: g.light ?? PlantLight.unknown,
          imageAsset: imagePath,
        );
    if (!mounted) return;
    setState(() {
      _adding = false;
      _added = error == null;
    });
    if (error != null) {
      spSnack(context, orderErrorText(context, error));
      return;
    }
    spSnack(context,
        _ar ? 'تمت إضافة ${g.title} إلى حديقتك' : '${g.title} is in your garden');
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guesses[_chosen];
    final ar = _ar;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SpPal.green.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SpPal.green.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_florist, size: 18, color: SpPal.green),
              const SizedBox(width: 6),
              Text(
                ar ? 'هذه النبتة:' : 'This plant is:',
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
              const Spacer(),
              Text(
                ar
                    ? 'نسبة التأكد ${(g.probability * 100).round()}%'
                    : '${(g.probability * 100).round()}% sure',
                style: SpTypography.labelSm.copyWith(
                  color: SpPal.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            g.title,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            g.name,
            style: SpTypography.labelMd.copyWith(
              color: SpPal.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (g.waterEveryDays != null)
                SpInkChip(
                  icon: Icons.water_drop_outlined,
                  iconColor: SpPal.green,
                  label: ar
                      ? 'الري كل ${arDays(g.waterEveryDays!)}'
                      : 'Water every ${g.waterEveryDays} days',
                ),
              if (g.light != null)
                SpInkChip(
                  icon: Icons.wb_sunny_outlined,
                  iconColor: SpPal.amber,
                  label: g.light!.label(context),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SpInkButton(
                key: const Key('doctor-add-to-garden'),
                label: _added
                    ? (ar ? 'تمت الإضافة ✓' : 'Added ✓')
                    : _adding
                        ? (ar ? 'جارٍ الإضافة...' : 'Adding...')
                        : (ar ? 'أضفها إلى حديقتي' : 'Add to my garden'),
                icon: _added ? null : Icons.add,
                onPressed: _added || _adding ? null : () => _add(g),
              ),
              const Spacer(),
              if (widget.guesses.length > 1)
                PopupMenuButton<int>(
                  tooltip: ar ? 'ليست هي؟' : 'Not it?',
                  color: SpPal.card,
                  onSelected: (i) => setState(() {
                    _chosen = i;
                    _added = false;
                  }),
                  itemBuilder: (_) => [
                    for (final (i, x) in widget.guesses.indexed)
                      if (i != _chosen)
                        PopupMenuItem(
                          value: i,
                          child: Text(
                            '${x.title} · ${(x.probability * 100).round()}%',
                          ),
                        ),
                  ],
                  child: Text(
                    ar ? 'ليست هي؟' : 'Not it?',
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
