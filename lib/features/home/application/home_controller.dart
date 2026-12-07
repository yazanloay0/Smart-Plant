import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/plant_care.dart';
import '../../my_garden/my_garden_controller.dart';
import '../../store/application/reviews_controller.dart';
import '../../store/application/store_controller.dart';

// The home page is built from the user's real data, nothing typed in here:
//   - care tasks come from "My garden": plants due for water today, overdue,
//     or watered today (shown as done);
//   - recommended plants come from the store: best rated plants in stock,
//     with the rating worked out from the reviews.

enum CareTaskKind { water, fertilize }

class CareTask {
  const CareTask({
    required this.id,
    required this.plantName,
    required this.imageAsset,
    required this.kind,
    required this.detailLabel,
    required this.detailAr,
    required this.scheduledLabel,
    required this.scheduledAr,
    this.isDone = false,
  });

  /// The garden plant's id.
  final String id;
  final String plantName;
  final String imageAsset;
  final CareTaskKind kind;

  /// "Every 7 days" / "كل 7 أيام".
  final String detailLabel;
  final String detailAr;

  /// "Today", "2 days late" / "اليوم"، "متأخرة يومين".
  final String scheduledLabel;
  final String scheduledAr;

  final bool isDone;

  bool get isPending => !isDone;
}

enum PlantBadge { brightLight, petFriendly, patioReady }

class RecommendedPlant {
  const RecommendedPlant({
    required this.id,
    required this.name,
    required this.botanicalName,
    required this.imageAsset,
    required this.priceLabel,
    required this.rating,
    required this.reviewCount,
    required this.badge,
  });

  final String id;
  final String name;

  /// Shown under the name; the company that sells it.
  final String botanicalName;
  final String imageAsset;
  final String priceLabel;
  final double rating;
  final int reviewCount;
  final PlantBadge badge;
}

class HomeState {
  const HomeState({required this.tasks, required this.plants});

  final List<CareTask> tasks;
  final List<RecommendedPlant> plants;

  int get pendingTaskCount => tasks.where((t) => t.isPending).length;

  String get tasksDueLabel {
    final int count = pendingTaskCount;
    if (count == 0) return 'All caught up';
    if (count == 1) return '1 task due';
    return '$count tasks due';
  }

  String get remainingLabel =>
      pendingTaskCount == 0 ? 'All Done' : '$pendingTaskCount Remaining';
}

String _arDays(int n) => switch (n) {
      1 => 'يوم',
      2 => 'يومين',
      _ when n <= 10 => '$n أيام',
      _ => '$n يوم',
    };

class HomeController extends Notifier<HomeState> {
  /// When each plant was last watered before a tap on this page, so the
  /// tick can be taken back.
  final Map<String, DateTime?> _beforeTap = {};

  @override
  HomeState build() {
    final now = DateTime.now();
    final tasks = <(CareTask, int)>[]; // with days until due, for sorting
    for (final p in ref.watch(gardenProvider)) {
      final every = p.waterEveryDays;
      final due = p.waterInDays(now);
      if (every == null || due == null) continue;
      final last = p.lastWatered;
      final wateredToday = last != null && daysBetween(last, now) == 0;
      if (!wateredToday && due > 0) continue; // not due yet

      final (String en, String ar) = wateredToday
          ? ('Watered today', 'تم ريّها اليوم')
          : due == 0
              ? ('Today', 'اليوم')
              : (
                  '${-due} day${due == -1 ? '' : 's'} late',
                  'متأخرة ${_arDays(-due)}'
                );
      tasks.add((
        CareTask(
          id: p.id,
          plantName: p.name,
          imageAsset: p.imageAsset ?? '',
          kind: CareTaskKind.water,
          detailLabel: 'Every $every day${every == 1 ? '' : 's'}',
          detailAr: every == 1 ? 'كل يوم' : 'كل ${_arDays(every)}',
          scheduledLabel: en,
          scheduledAr: ar,
          isDone: wateredToday,
        ),
        wateredToday ? 1 << 20 : due
      ));
    }
    // Most overdue first, done ones last.
    tasks.sort((a, b) => a.$2.compareTo(b.$2));

    // Best rated plants that are in stock.
    final store = ref.watch(storeControllerProvider);
    final candidates = [
      for (final p in store.products)
        if (p.approved && p.stock > 0 && p.isPlant)
          (product: p, rating: ref.watch(productRatingProvider(p.id))),
    ]..sort((a, b) {
        final r = b.rating.average.compareTo(a.rating.average);
        return r != 0 ? r : b.rating.count.compareTo(a.rating.count);
      });
    final plants = [
      for (final c in candidates.take(3))
        RecommendedPlant(
          id: c.product.id,
          name: c.product.name,
          botanicalName: c.product.nursery,
          imageAsset: c.product.imageAsset,
          priceLabel: c.product.priceLabel,
          rating: c.rating.average,
          reviewCount: c.rating.count,
          badge: c.product.categoryTags.contains(StoreCategory.petFriendly)
              ? PlantBadge.petFriendly
              : c.product.categoryTags.contains(StoreCategory.outdoor)
                  ? PlantBadge.patioReady
                  : PlantBadge.brightLight,
        ),
    ];

    return HomeState(tasks: [for (final t in tasks) t.$1], plants: plants);
  }

  /// Tick: the plant is watered now (saved in My garden). Tick again on the
  /// same day to take it back.
  void toggleTaskDone(String plantId) {
    final garden = ref.read(gardenProvider.notifier);
    final task = state.tasks.where((t) => t.id == plantId).firstOrNull;
    if (task == null) return;
    if (task.isDone) {
      if (!_beforeTap.containsKey(plantId)) return; // watered elsewhere
      garden.undoWater(plantId, _beforeTap.remove(plantId));
    } else {
      final plant = ref.read(gardenProvider).where((p) => p.id == plantId);
      _beforeTap[plantId] = plant.firstOrNull?.lastWatered;
      garden.water(plantId);
    }
  }
}

final homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);
