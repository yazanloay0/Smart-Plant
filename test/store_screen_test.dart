// Widget tests for the Store tab (`smart_planet_plant_store_marketplace`).
//
// Conventions shared with the other suites: fixed pump beats (never
// pumpAndSettle), Keys for every test target, honest stubs asserted by
// their SnackBar copy. The chip row is a horizontal ListView, so off-screen
// chips (Ceramics, Succulents, ...) are scrolled into view before taps.
//
// Run with: flutter test test/store_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/store/presentation/screens/store_screen.dart';

Future<void> _pumpStore(
  WidgetTester tester, {
  VoidCallback? onOpenAiDoctor,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: StoreScreen(
            onOpenAiDoctor: onOpenAiDoctor ?? () {},
          ),
        ),
      ),
    ),
  );
  // Fixed beat: first frame + product image errorBuilders settle here.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _scrollTo(Finder finder, WidgetTester tester) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('StoreScreen', () {
    testWidgets('renders the full mock: header, search, chips, promo, grid',
        (tester) async {
      await _pumpStore(tester);

      // Header: breadcrumb + the three entry points, seeded badge "2".
      expect(find.text('Store'), findsOneWidget);
      expect(find.byKey(const Key('store-bell')), findsOneWidget);
      expect(find.byKey(const Key('store-cart')), findsOneWidget);
      expect(find.byKey(const Key('store-avatar')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('store-cart')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );

      // Title block + search.
      expect(find.text('CURATED MARKETPLACE'), findsOneWidget);
      expect(find.text('Find Your Plant'), findsOneWidget);
      expect(find.byKey(const Key('store-scan')), findsOneWidget);
      expect(
        find.text('Search plants, ceramic pots, care tools...'),
        findsOneWidget,
      );

      // Category chips that fit the 800 dp test viewport without scrolling.
      expect(find.text('All Plants'), findsOneWidget);
      expect(find.text('Indoor'), findsOneWidget);
      expect(find.text('Low Light'), findsOneWidget);
      expect(find.text('Pet Friendly'), findsOneWidget);

      // Sort pills (label + value render as separate Text widgets).
      expect(find.textContaining('Sort:'), findsOneWidget);
      expect(find.text('Popularity'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);

      // Promo banner.
      expect(find.text('Limited Offer'), findsOneWidget);
      expect(find.text('Ends Sunday'), findsOneWidget);
      expect(find.text('Spring Botanical Sale'), findsOneWidget);
      expect(find.text('Shop Curated'), findsOneWidget);

      // Featured grid: derived counter + all six seeded cards (the grid is
      // shrinkWrap, so every card is built and text-findable).
      expect(find.text('Featured Botanicals'), findsOneWidget);
      expect(find.text('6 items'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
      expect(find.text('ZZ Plant'), findsOneWidget);
      expect(find.text('Bird of Paradise'), findsOneWidget);
      expect(find.text('Peace Lily'), findsOneWidget);
      expect(find.text('Organic Neem Spray'), findsOneWidget);
      expect(find.text('Nordic Pot (8")'), findsOneWidget);
      expect(find.text(r'$34.00'), findsOneWidget);
      expect(find.text(r'$42.00'), findsOneWidget,
          reason: 'struck-through original on the discounted card');
      expect(find.text('-19%'), findsOneWidget);

      // Sticky cart bar with the mock's seeded copy.
      expect(find.text('2 items in cart'), findsOneWidget);
      expect(find.text(r'$62.00 total'), findsOneWidget);
      expect(find.text('View Cart'), findsOneWidget);
    });

    testWidgets('category chips filter the grid, including the empty state',
        (tester) async {
      await _pumpStore(tester);

      // "Ceramics" sits at the end of the chip row: scroll the chip list
      // (second Scrollable in the tree) until it is tappable.
      await tester.scrollUntilVisible(
        find.byKey(const Key('category-ceramics')),
        200,
        scrollable: find.byType(Scrollable).at(1),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('category-ceramics')));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('Nordic Pot (8")'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsNothing);

      // "Succulents" has no products yet -> the honest empty state.
      await tester.scrollUntilVisible(
        find.byKey(const Key('category-succulents')),
        200,
        scrollable: find.byType(Scrollable).at(1),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('category-succulents')));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byKey(const Key('store-empty')), findsOneWidget);
      expect(find.text('Nothing in this category yet'), findsOneWidget);
      expect(find.text('0 items'), findsOneWidget);

      // Back to "All Plants" restores the full grid.
      await tester.scrollUntilVisible(
        find.byKey(const Key('category-allPlants')),
        200,
        scrollable: find.byType(Scrollable).at(1),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('category-allPlants')));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('6 items'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
    });

    testWidgets('search narrows the grid and clearing it restores everything',
        (tester) async {
      await _pumpStore(tester);

      await tester.enterText(
        find.byKey(const Key('store-search-field')),
        'lily',
      );
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('Peace Lily'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('store-search-field')),
        '',
      );
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('6 items'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
    });

    testWidgets('wishlist heart fills and empties per card', (tester) async {
      await _pumpStore(tester);

      Finder monsteraHeart(IconData icon) => find.descendant(
            of: find.byKey(const Key('wishlist-monstera')),
            matching: find.byIcon(icon),
          );

      expect(monsteraHeart(Icons.favorite_outline), findsOneWidget);

      await tester.tap(find.byKey(const Key('wishlist-monstera')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(monsteraHeart(Icons.favorite), findsOneWidget);
      expect(monsteraHeart(Icons.favorite_outline), findsNothing);

      await tester.tap(find.byKey(const Key('wishlist-monstera')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(monsteraHeart(Icons.favorite_outline), findsOneWidget);
    });

    testWidgets('add to cart updates header badge and the sticky cart bar',
        (tester) async {
      await _pumpStore(tester);

      // Seed: 2 items / $62.00. Add one more ZZ Plant ($28.00).
      await tester.tap(find.byKey(const Key('add-cart-zz-plant')));
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.descendant(
          of: find.byKey(const Key('store-cart')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(find.text('3 items in cart'), findsOneWidget);
      expect(find.text(r'$90.00 total'), findsOneWidget);

      // "View Cart" is an honest checkout stub.
      await tester.tap(find.byKey(const Key('view-cart')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text('Cart & checkout ships with its own feature module.'),
        findsOneWidget,
      );
    });

    testWidgets('"Scan Plant to Buy Similar" fires the cross-tab callback',
        (tester) async {
      int scanCalls = 0;
      await _pumpStore(
        tester,
        onOpenAiDoctor: () => scanCalls++,
      );

      await tester.tap(find.byKey(const Key('store-scan')));
      await tester.pump(const Duration(milliseconds: 100));

      expect(scanCalls, 1,
          reason: 'the shell wires this callback to the AI Doctor tab');
    });
  });
}
