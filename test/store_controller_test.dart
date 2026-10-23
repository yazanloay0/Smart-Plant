/// Unit tests for [StoreController] / [StoreState] - pure application layer,
/// no widgets. The seed mirrors the store mock exactly: 6 products with
/// verbatim badges/nurseries/ratings/prices, and a cart whose sticky bar
/// reads "2 items in cart / $62.00 total" (Monstera $34.00 + ZZ $28.00).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/store/application/store_controller.dart';

void main() {
  ProviderContainer containerOf() {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  group('StoreState.seeded', () {
    test('mirrors the mock grid: 6 products, cart 2 items / \$62.00', () {
      final StoreState state = StoreState.seeded;

      expect(state.products, hasLength(6));
      expect(state.selectedCategory, StoreCategory.allPlants);
      expect(state.searchQuery, isEmpty);
      expect(state.wishlistedIds, isEmpty,
          reason: 'all hearts start off, as in the mock');
      expect(state.cartQuantities, <String, int>{'monstera': 1, 'zz-plant': 1});
      expect(state.cartItemCount, 2);
      expect(state.cartTotal, closeTo(62.00, 0.001),
          reason: '34.00 + 28.00 = the mock cart bar total');
      expect(state.cartCountLabel, '2 items in cart');
      expect(state.cartTotalLabel, '\$62.00 total');
      expect(state.itemsCountLabel, '6 items');

      // Grid order + verbatim copy from the mock, top to bottom.
      expect(
        state.products.map((StoreProduct product) => product.id),
        <String>[
          'monstera',
          'zz-plant',
          'bird-of-paradise',
          'peace-lily',
          'neem-spray',
          'nordic-pot',
        ],
      );
      final StoreProduct monstera = state.products.first;
      expect(monstera.badgeLabel, 'Best Seller');
      expect(monstera.discountLabel, '-19%');
      expect(monstera.oldPriceLabel, r'$42.00');
      expect(monstera.priceLabel, r'$34.00');
      expect(monstera.nursery, 'GreenRoots Nursery');
      expect(monstera.rating, 4.9);
      expect(monstera.reviewCount, 240);
    });

    test('category filter: ceramics shows only the pot, low light two plants',
        () {
      final StoreState state = StoreState.seeded;

      final StoreState ceramics =
          state.copyWith(selectedCategory: StoreCategory.ceramics);
      expect(
        ceramics.visibleProducts.map((StoreProduct product) => product.id),
        <String>['nordic-pot'],
      );
      expect(ceramics.itemsCountLabel, '1 item');

      final StoreState lowLight =
          state.copyWith(selectedCategory: StoreCategory.lowLight);
      expect(
        lowLight.visibleProducts.map((StoreProduct product) => product.id),
        <String>['zz-plant', 'peace-lily'],
      );

      // Care gear (Neem Spray) has no tags: "All Plants" only.
      final StoreState indoor =
          state.copyWith(selectedCategory: StoreCategory.indoor);
      expect(
        indoor.visibleProducts.map((StoreProduct product) => product.id),
        isNot(contains('neem-spray')),
      );
      final StoreState all = indoor.copyWith(
        selectedCategory: StoreCategory.allPlants,
      );
      expect(all.visibleProducts, hasLength(6));
    });

    test('empty category: succulents has no matches yet (honest empty state)',
        () {
      final StoreState state = StoreState.seeded.copyWith(
        selectedCategory: StoreCategory.succulents,
      );

      expect(state.visibleProducts, isEmpty);
      expect(state.itemsCountLabel, '0 items');
    });

    test('search narrows by name or nursery and combines with the category',
        () {
      final StoreState state = StoreState.seeded;

      final StoreState lily = state.copyWith(searchQuery: 'lily');
      expect(
        lily.visibleProducts.map((StoreProduct product) => product.id),
        <String>['peace-lily'],
        reason: 'matches by product name, case-insensitive',
      );

      final StoreState nursery = state.copyWith(searchQuery: 'urban');
      expect(
        nursery.visibleProducts.map((StoreProduct product) => product.id),
        <String>['zz-plant'],
        reason: 'matches by nursery name',
      );

      // Combined: indoor + "bird" only surfaces the Bird of Paradise.
      final StoreState combined = state.copyWith(
        selectedCategory: StoreCategory.indoor,
        searchQuery: 'bird',
      );
      expect(
        combined.visibleProducts.map((StoreProduct product) => product.id),
        <String>['bird-of-paradise'],
      );

      // A query with no matches yields the honest empty set.
      expect(
        state.copyWith(searchQuery: 'cactus').visibleProducts,
        isEmpty,
      );

      // Whitespace-only queries behave like an empty search.
      expect(
        state.copyWith(searchQuery: '   ').visibleProducts,
        hasLength(6),
      );
    });
  });

  group('StoreController', () {
    test('setCategory switches the chip and the derived counter follows',
        () {
      final ProviderContainer container = containerOf();
      final StoreController controller =
          container.read(storeControllerProvider.notifier);

      expect(
        container.read(storeControllerProvider).selectedCategory,
        StoreCategory.allPlants,
      );

      controller.setCategory(StoreCategory.airPurifying);
      final StoreState state = container.read(storeControllerProvider);
      expect(state.selectedCategory, StoreCategory.airPurifying);
      expect(state.itemsCountLabel, '1 item',
          reason: 'only the Peace Lily carries the air-purifying tag');
      expect(
        state.visibleProducts.single.id,
        'peace-lily',
      );
    });

    test('wishlist hearts toggle independently per product', () {
      final ProviderContainer container = containerOf();
      final StoreController controller =
          container.read(storeControllerProvider.notifier);

      expect(
        container.read(storeControllerProvider).isWishlisted('monstera'),
        isFalse,
      );

      controller.toggleWishlist('monstera');
      expect(
        container.read(storeControllerProvider).isWishlisted('monstera'),
        isTrue,
      );
      controller.toggleWishlist('nordic-pot');
      expect(
        container.read(storeControllerProvider).wishlistedIds,
        <String>{'monstera', 'nordic-pot'},
      );

      // Second tap empties the heart again.
      controller.toggleWishlist('monstera');
      expect(
        container.read(storeControllerProvider).isWishlisted('monstera'),
        isFalse,
      );
      expect(
        container.read(storeControllerProvider).isWishlisted('nordic-pot'),
        isTrue,
      );
    });

    test('addToCart bumps quantity, count and total from one map', () {
      final ProviderContainer container = containerOf();
      final StoreController controller =
          container.read(storeControllerProvider.notifier);

      // Seed: 2 items / $62.00.
      controller.addToCart('zz-plant');
      final StoreState afterZz = container.read(storeControllerProvider);
      expect(afterZz.cartItemCount, 3);
      expect(afterZz.cartTotal, closeTo(90.00, 0.001),
          reason: '34.00 + 28.00 + 28.00');
      expect(afterZz.cartCountLabel, '3 items in cart');
      expect(afterZz.cartTotalLabel, '\$90.00 total');

      controller.addToCart('nordic-pot');
      final StoreState afterPot = container.read(storeControllerProvider);
      expect(afterPot.cartItemCount, 4);
      expect(afterPot.cartTotal, closeTo(112.00, 0.001));

      // Prices with cents stay exact: add two Neem Sprays ($14.50 each).
      controller.addToCart('neem-spray');
      controller.addToCart('neem-spray');
      expect(
        container.read(storeControllerProvider).cartTotal,
        closeTo(141.00, 0.001),
      );
      expect(
        container.read(storeControllerProvider).cartCountLabel,
        '6 items in cart',
      );
    });
  });
}
