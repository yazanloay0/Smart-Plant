import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which care action a task asks for. Purely semantic here - the presentation
/// layer maps each kind to its chip colors and detail icon, so the application
/// layer stays free of `Material` imports.
enum CareTaskKind { water, fertilize }

/// One row of the "Today's Plant Care" section on the home dashboard.
///
/// Hand-rolled immutable model (no freezed / build_runner), same convention
/// as [SignUpFormData] in the auth module.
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

  /// Second line of the card, e.g. "Water (350ml)" / "Organic Fertilizer".
  final String detailLabel;

  /// Right side of the detail line, e.g. "10:00 AM".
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

/// Merchandising badge pinned to a recommended product's photo.
enum PlantBadge { brightLight, petFriendly, patioReady }

/// One card of the "Recommended For Your Home" carousel.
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

/// Immutable dashboard state for the home tab.
///
/// Everything the mock renders as a number lives here so the UI can stay a
/// pure reflection: the "2 tasks due" chip, the "2 Remaining" pill, the cart
/// badge on the header bag icon and the wishlist hearts are all derived.
class HomeState {
  const HomeState({
    required this.tasks,
    required this.plants,
    required this.wishlistedIds,
    required this.cartItemCount,
    required this.plantCount,
  });

  /// Seed mirrors the home mock exactly: two pending care cards (Monstera
  /// water / Snake Plant fertilize), three recommended products, cart badge
  /// at 2, six plants in the household.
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

  /// Product ids whose heart is filled. The mock starts with all hearts off.
  final Set<String> wishlistedIds;

  /// Drives the little green badge on the header's bag icon ("2" in the mock).
  final int cartItemCount;

  /// Copy in the subtitle reads "your 6 plants" straight from the mock.
  final int plantCount;

  int get pendingTaskCount =>
      tasks.where((CareTask task) => task.isPending).length;

  /// Header chip copy with plural handling ("2 tasks due" / "1 task due").
  String get tasksDueLabel {
    final int count = pendingTaskCount;
    if (count == 0) return 'All caught up';
    if (count == 1) return '1 task due';
    return '$count tasks due';
  }

  /// Section pill copy; the empty state gets an honest "All Done".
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

/// Dashboard controller: taps on the home screen mutate this one object and
/// every counter on the screen re-derives from it.
class HomeController extends Notifier<HomeState> {
  @override
  HomeState build() => HomeState.seeded;

  /// The round check button on a care card. Toggling is idempotent per id,
  /// and the "N Remaining" pill / "N tasks due" chip follow automatically.
  void toggleTaskDone(String taskId) {
    state = state.copyWith(
      tasks: <CareTask>[
        for (final CareTask task in state.tasks)
          if (task.id == taskId)
            task.copyWith(isDone: !task.isDone)
          else
            task,
      ],
    );
  }

  /// Heart toggle on a recommended card.
  void toggleWishlist(String plantId) {
    final Set<String> next = Set<String>.of(state.wishlistedIds);
    if (!next.add(plantId)) next.remove(plantId);
    state = state.copyWith(wishlistedIds: next);
  }

  /// The dark "+" button on a recommended card bumps the header cart badge.
  void addToCart(String plantId) {
    state = state.copyWith(cartItemCount: state.cartItemCount + 1);
  }
}

final homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);
