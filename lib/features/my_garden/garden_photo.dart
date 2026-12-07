import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/sp_tatreez.dart';
import '../../core/widgets/sp_image.dart';
import '../store/application/store_controller.dart';
import 'my_garden_controller.dart';

/// The photo of a garden plant: its own photo, else the photo of the same
/// plant in our store, else its icon on its colour.
class GardenPlantPhoto extends ConsumerWidget {
  const GardenPlantPhoto({super.key, required this.plant, this.iconSize = 40});

  final GardenPlant plant;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = plant.imageAsset;
    final path = (own != null && own.isNotEmpty)
        ? own
        : storePhotoFor(ref.watch(storeControllerProvider).products, plant);
    Widget fallback() => ColoredBox(
          color: plant.color,
          child: Center(
            child: Icon(plant.icon, size: iconSize, color: SpPal.green),
          ),
        );
    if (path == null) return fallback();
    return spImage(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }
}

/// A store product with the same name as the plant ("مونستيرا" finds
/// "مونستيرا ألبو"), for its photo.
String? storePhotoFor(List<StoreProduct> products, GardenPlant plant) {
  String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();
  final keys = [
    for (final k in [plant.name, plant.type ?? ''])
      if (norm(k).length >= 3) norm(k),
  ];
  if (keys.isEmpty) return null;
  for (final p in products) {
    if (p.imageAsset.isEmpty || p.imageAsset.startsWith('icon:')) continue;
    final names = [norm(p.name), norm(p.nameAr ?? '')];
    for (final k in keys) {
      for (final n in names) {
        if (n.isEmpty) continue;
        final first = k.split(' ').first;
        if (n.contains(k) || (first.length >= 4 && n.contains(first))) {
          return p.imageAsset;
        }
      }
    }
  }
  return null;
}
