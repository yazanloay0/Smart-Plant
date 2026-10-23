/// Unit tests for [HomeController] / [HomeState] - pure application layer,
/// no widgets. The seed mirrors the home mock exactly, so every test here
/// reads like a diff against the design: counters, plural copy, hearts and
/// the cart badge are all derived from one state object.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/home/application/home_controller.dart';

void main() {
  ProviderContainer containerOf() {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  group('HomeState.seeded', () {
    test('mirrors the home mock: 2 pending tasks, 3 products, cart 2, 6 plants',
        () {
      final HomeState state = HomeState.seeded;

      expect(state.tasks, hasLength(2));
      expect(state.pendingTaskCount, 2);
      expect(state.plants, hasLength(3));
      expect(state.cartItemCount, 2);
      expect(state.plantCount, 6);
      expect(state.wishlistedIds, isEmpty,
          reason: 'all hearts start off, as in the mock');

      // First card = Monstera water at 10:00 AM; second = Snake Plant
      // fertilize at 2:00 PM - same order as the design.
      expect(state.tasks[0].id, 'monstera-water');
      expect(state.tasks[0].kind, CareTaskKind.water);
      expect(state.tasks[0].detailLabel, 'Water (350ml)');
      expect(state.tasks[0].scheduledLabel, '10:00 AM');
      expect(state.tasks[1].id, 'snake-fertilize');
      expect(state.tasks[1].kind, CareTaskKind.fertilize);
      expect(state.tasks[1].scheduledLabel, '2:00 PM');

      // Carousel order + price copy straight from the mock.
      expect(
        state.plants.map((RecommendedPlant plant) => plant.priceLabel),
        <String>[r'$45.00', r'$32.00', r'$68.00'],
      );
      expect(
        state.plants.map((RecommendedPlant plant) => plant.badge),
        <PlantBadge>[
          PlantBadge.brightLight,
          PlantBadge.petFriendly,
          PlantBadge.patioReady,
        ],
      );
    });

    test('plural copy: "2 tasks due" -> "1 task due" -> "All caught up"', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);

      expect(controller.state.tasksDueLabel, '2 tasks due');

      controller.toggleTaskDone('monstera-water');
      expect(controller.state.tasksDueLabel, '1 task due');

      controller.toggleTaskDone('snake-fertilize');
      expect(controller.state.tasksDueLabel, 'All caught up');
      expect(controller.state.remainingLabel, 'All Done',
          reason: 'the pill swaps to the honest empty-state copy');
    });
  });

  group('toggleTaskDone', () {
    test('recounts pending tasks and drives the "N Remaining" pill', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);

      expect(controller.state.remainingLabel, '2 Remaining');

      controller.toggleTaskDone('monstera-water');
      expect(controller.state.pendingTaskCount, 1);
      expect(controller.state.remainingLabel, '1 Remaining');

      controller.toggleTaskDone('snake-fertilize');
      expect(controller.state.pendingTaskCount, 0);
      expect(controller.state.remainingLabel, 'All Done');
    });

    test('is idempotent per card: toggling twice restores the seed', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);

      controller.toggleTaskDone('monstera-water');
      expect(controller.state.pendingTaskCount, 1);

      controller.toggleTaskDone('monstera-water');
      expect(controller.state.pendingTaskCount, 2);
      expect(
        controller.state.tasks
            .firstWhere((CareTask task) => task.id == 'monstera-water')
            .isDone,
        isFalse,
      );

      // Untouched card stays pending.
      expect(controller.state.tasks[1].isPending, isTrue);
    });
  });

  group('toggleWishlist', () {
    test('fills a heart on first tap and empties it on the second', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);
      const String plantId = 'fiddle-leaf-fig';

      expect(controller.state.isWishlisted(plantId), isFalse);

      controller.toggleWishlist(plantId);
      expect(controller.state.isWishlisted(plantId), isTrue);
      expect(controller.state.wishlistedIds, <String>{plantId});

      controller.toggleWishlist(plantId);
      expect(controller.state.isWishlisted(plantId), isFalse);
      expect(controller.state.wishlistedIds, isEmpty);
    });

    test('tracks hearts independently per product', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);

      controller.toggleWishlist('calathea-orbifolia');
      controller.toggleWishlist('olive-tree');
      expect(controller.state.isWishlisted('calathea-orbifolia'), isTrue);
      expect(controller.state.isWishlisted('olive-tree'), isTrue);
      expect(controller.state.isWishlisted('fiddle-leaf-fig'), isFalse);
      expect(controller.state.wishlistedIds, hasLength(2));
    });
  });

  group('addToCart', () {
    test('bumps the header badge from the seeded 2, one per tap', () {
      final HomeController controller =
          containerOf().read(homeControllerProvider.notifier);

      expect(controller.state.cartItemCount, 2);

      controller.addToCart('olive-tree');
      expect(controller.state.cartItemCount, 3);

      controller.addToCart('olive-tree');
      expect(controller.state.cartItemCount, 4,
          reason: 'the mock has no per-plant dedupe on the "+" button');
    });
  });
}
