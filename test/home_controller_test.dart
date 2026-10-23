// Unit tests for the home dashboard state (v1.9).
//
// Same harness as auth_controller_test.dart / sign_up_controller_test.dart:
// no widgets - we drive [HomeController] through a [ProviderContainer] and
// assert on the published [HomeState]. Everything the mock renders as a
// number is checkable here in milliseconds: pending-task counters and their
// pluralized copy, wishlist toggles, and the cart badge accumulation.
//
// Run with: flutter test test/home_controller_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/home/application/home_controller.dart';

void main() {
  group('HomeState - seeded to mirror the mock', () {
    test('seed matches the home dashboard design', () {
      const state = HomeState.seeded;

      expect(state.tasks.length, 2);
      expect(state.pendingTaskCount, 2);
      expect(state.tasksDueLabel, '2 tasks due');
      expect(state.remainingLabel, '2 Remaining');
      expect(state.plants.length, 3);
      expect(state.wishlistedIds, isEmpty);
      // The header bag badge shows "2" in the mock; so does the seed.
      expect(state.cartItemCount, 2);
      // "your 6 plants" in the subtitle copy.
      expect(state.plantCount, 6);
      // Card identities straight from the mock.
      expect(state.tasks[0].plantName, 'Monstera Deliciosa');
      expect(state.tasks[0].kind, CareTaskKind.water);
      expect(state.tasks[1].plantName, 'Snake Plant Laurentii');
      expect(state.tasks[1].kind, CareTaskKind.fertilize);
      expect(
        state.plants.map((p) => p.name),
        ['Fiddle Leaf Fig', 'Calathea Orbifolia', 'Olive Tree'],
      );
    });
  });

  group('HomeController - care task toggles', () {
    test('toggles only the tapped task', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      controller.toggleTaskDone('monstera-water');

      final state = container.read(homeControllerProvider);
      expect(state.tasks[0].isDone, isTrue);
      expect(state.tasks[1].isDone, isFalse);
      expect(state.pendingTaskCount, 1);
    });

    test('counters re-derive through done -> all done -> undone', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      controller.toggleTaskDone('monstera-water');
      var state = container.read(homeControllerProvider);
      expect(state.remainingLabel, '1 Remaining');
      expect(state.tasksDueLabel, '1 task due');

      controller.toggleTaskDone('snake-fertilize');
      state = container.read(homeControllerProvider);
      expect(state.pendingTaskCount, 0);
      // The empty state gets honest copy instead of a bare "0".
      expect(state.remainingLabel, 'All Done');
      expect(state.tasksDueLabel, 'All caught up');

      controller.toggleTaskDone('monstera-water');
      state = container.read(homeControllerProvider);
      expect(state.pendingTaskCount, 1);
      expect(state.remainingLabel, '1 Remaining');
      expect(state.tasksDueLabel, '1 task due');
    });

    test('toggle roundtrip is idempotent per id', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      controller.toggleTaskDone('snake-fertilize');
      controller.toggleTaskDone('snake-fertilize');

      final state = container.read(homeControllerProvider);
      expect(state.tasks[1].isDone, isFalse);
      expect(state.pendingTaskCount, 2);
    });
  });

  group('HomeController - wishlist', () {
    test('heart adds then removes the product id', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      controller.toggleWishlist('fiddle-leaf-fig');
      expect(container.read(homeControllerProvider).isWishlisted('fiddle-leaf-fig'),
          isTrue);

      controller.toggleWishlist('fiddle-leaf-fig');
      expect(container.read(homeControllerProvider).isWishlisted('fiddle-leaf-fig'),
          isFalse);
    });
  });

  group('HomeController - cart', () {
    test('add-to-cart accumulates on top of the seeded badge', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      controller.addToCart('calathea-orbifolia');
      expect(container.read(homeControllerProvider).cartItemCount, 3);

      controller.addToCart('olive-tree');
      expect(container.read(homeControllerProvider).cartItemCount, 4);
    });

    test('publishes a NEW state object (no in-place mutation)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(homeControllerProvider.notifier);

      final HomeState before = container.read(homeControllerProvider);
      controller.addToCart('fiddle-leaf-fig');
      final HomeState after = container.read(homeControllerProvider);

      expect(identical(before, after), isFalse);
      // The old snapshot keeps its own count - Riverpod state must be
      // immutable so listeners can diff reliably.
      expect(before.cartItemCount, 2);
      expect(after.cartItemCount, 3);
    });
  });
}
