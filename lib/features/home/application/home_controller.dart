import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CareTaskKind { water, fertilize }

class CareTask {
  const CareTask({
    required this.id,
    required this.plantName,
    required this.imageAsset,
    required this.kind,
    required this.detailLabel,
    required this.scheduledLabel,
    this.isDone = false,
  });

  final String id;
  final String plantName;
  final String imageAsset;
  final CareTaskKind kind;

  final String detailLabel;

  final String scheduledLabel;

  final bool isDone;

  bool get isPending => !isDone;

  CareTask copyWith({bool? isDone}) => CareTask(
        id: id,
        plantName: plantName,
        imageAsset: imageAsset,
        kind: kind,
        detailLabel: detailLabel,
        scheduledLabel: scheduledLabel,
        isDone: isDone ?? this.isDone,
      );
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
  final String botanicalName;
  final String imageAsset;
  final String priceLabel;
  final double rating;
  final int reviewCount;
  final PlantBadge badge;
}

class HomeState {
  const HomeState({
    required this.tasks,
    required this.plants,
    required this.wishlistedIds,
    required this.cartItemCount,
    required this.plantCount,
  });

  static const HomeState seeded = HomeState(
    tasks: <CareTask>[
      CareTask(
        id: 'monstera-water',
        plantName: 'Monstera Deliciosa',
        imageAsset: 'assets/images/monty_deliciosa.jpg',
        kind: CareTaskKind.water,
        detailLabel: 'Water (350ml)',
        scheduledLabel: '10:00 AM',
      ),
      CareTask(
        id: 'snake-fertilize',
        plantName: 'Snake Plant Laurentii',
        imageAsset: 'assets/images/snake_plant_laurentii.jpg',
        kind: CareTaskKind.fertilize,
        detailLabel: 'Organic Fertilizer',
        scheduledLabel: '2:00 PM',
      ),
    ],
    plants: <RecommendedPlant>[
      RecommendedPlant(
        id: 'fiddle-leaf-fig',
        name: 'Fiddle Leaf Fig',
        botanicalName: 'Ficus Lyrata',
        imageAsset: 'assets/images/fiddle_leaf_fig.jpg',
        priceLabel: r'$45.00',
        rating: 4.9,
        reviewCount: 128,
        badge: PlantBadge.brightLight,
      ),
      RecommendedPlant(
        id: 'calathea-orbifolia',
        name: 'Calathea Orbifolia',
        botanicalName: 'Calathea prayer plant',
        imageAsset: 'assets/images/calathea_orbifolia.jpg',
        priceLabel: r'$32.00',
        rating: 4.8,
        reviewCount: 85,
        badge: PlantBadge.petFriendly,
      ),
      RecommendedPlant(
        id: 'olive-tree',
        name: 'Olive Tree',
        botanicalName: 'Olea Europaea',
        imageAsset: 'assets/images/olive_tree.jpg',
        priceLabel: r'$68.00',
        rating: 5.0,
        reviewCount: 42,
        badge: PlantBadge.patioReady,
      ),
    ],
    wishlistedIds: <String>{},
    cartItemCount: 2,
    plantCount: 6,
  );

  final List<CareTask> tasks;
  final List<RecommendedPlant> plants;

  final Set<String> wishlistedIds;

  final int cartItemCount;

  final int plantCount;

  int get pendingTaskCount =>
      tasks.where((CareTask task) => task.isPending).length;

  String get tasksDueLabel {
    final int count = pendingTaskCount;
    if (count == 0) return 'All caught up';
    if (count == 1) return '1 task due';
    return '$count tasks due';
  }

  String get remainingLabel =>
      pendingTaskCount == 0 ? 'All Done' : '$pendingTaskCount Remaining';

  bool isWishlisted(String plantId) => wishlistedIds.contains(plantId);

  HomeState copyWith({
    List<CareTask>? tasks,
    Set<String>? wishlistedIds,
    int? cartItemCount,
  }) {
    return HomeState(
      tasks: tasks ?? this.tasks,
      plants: plants,
      wishlistedIds: wishlistedIds ?? this.wishlistedIds,
      cartItemCount: cartItemCount ?? this.cartItemCount,
      plantCount: plantCount,
    );
  }
}

class HomeController extends Notifier<HomeState> {
  @override
  HomeState build() => HomeState.seeded;

  void toggleTaskDone(String taskId) {
    state = state.copyWith(
      tasks: <CareTask>[
        for (final CareTask task in state.tasks)
          if (task.id == taskId) task.copyWith(isDone: !task.isDone) else task,
      ],
    );
  }

  void toggleWishlist(String plantId) {
    final Set<String> next = Set<String>.of(state.wishlistedIds);
    if (!next.add(plantId)) next.remove(plantId);
    state = state.copyWith(wishlistedIds: next);
  }

  void addToCart(String plantId) {
    state = state.copyWith(cartItemCount: state.cartItemCount + 1);
  }
}

final homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);
