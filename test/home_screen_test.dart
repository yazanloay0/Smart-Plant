// Widget tests for the home dashboard (Stitch smart_planet_home_dashboard).
//
// The dashboard is a pure reflection of [homeControllerProvider]: every
// number the mock renders (tasks-due chip, remaining pill, cart badge,
// hearts) re-derives from controller taps. These tests pin the render map,
// the live counters, the wishlist/cart interactions and the honest module
// stubs.
//
// Pump beats are fixed - never pumpAndSettle. The product carousel is a
// horizontal ListView.builder, so its cards only exist in the tree once the
// region is scrolled into view; the wishlist/cart tests scroll first.
//
// Run with: flutter test test/home_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/home/presentation/screens/home_screen.dart';

Future<void> _pumpHome(WidgetTester tester, {VoidCallback? onOpenAiDoctor}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            onOpenAiDoctor: onOpenAiDoctor ?? () {},
          ),
        ),
      ),
    ),
  );
  // Fixed beat: first frame + image errorBuilders settle here.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _scrollTo(Finder finder, WidgetTester tester) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('HomeScreen', () {
    testWidgets('renders the full mock: header, greeting, stats, care, teaser',
        (tester) async {
      await _pumpHome(tester);

      // Header: breadcrumb + the three action anchors.
      expect(find.text('Home'), findsOneWidget);
      expect(find.byKey(const Key('header-bell')), findsOneWidget);
      expect(find.byKey(const Key('header-cart')), findsOneWidget);
      expect(find.byKey(const Key('header-avatar')), findsOneWidget);
      // Seeded cart badge straight from the mock: 2.
      expect(
        find.descendant(
          of: find.byKey(const Key('header-cart')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );

      // Greeting block with the live tasks chip.
      expect(find.text('Good morning,\nElena'), findsOneWidget);
      expect(find.text('2 tasks due'), findsOneWidget);
      expect(
        find.text("Let's keep your 6 plants happy and thriving today."),
        findsOneWidget,
      );

      // Telemetry snapshot: three stat cards.
      expect(find.text('Moisture'), findsOneWidget);
      expect(find.text('64%'), findsOneWidget);
      expect(find.text('Exposure'), findsOneWidget);
      expect(find.text('Optimum'), findsOneWidget);
      expect(find.text('Room Temp'), findsOneWidget);
      expect(find.text('22\u00B0C'), findsOneWidget);

      // Today's Plant Care: both seeded cards, in mock order.
      expect(find.text("Today's Plant Care"), findsOneWidget);
      expect(find.text('2 Remaining'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
      expect(find.text('Water (350ml)'), findsOneWidget);
      expect(find.text('10:00 AM'), findsOneWidget);
      expect(find.text('Snake Plant Laurentii'), findsOneWidget);
      expect(find.text('Organic Fertilizer'), findsOneWidget);
      expect(find.text('2:00 PM'), findsOneWidget);

      // AI Doctor teaser.
      expect(find.text('Smart Telemetry'), findsOneWidget);
      expect(find.text('Is your plant feeling sick or drooping?'),
          findsOneWidget);
      expect(find.text('Scan My Plant'), findsOneWidget);

      // Seasonal tip footnote.
      expect(find.text('SEASONAL TIP'), findsOneWidget);
      expect(find.text('Spring Awakening'), findsOneWidget);
    });

    testWidgets('toggling care tasks recounts chip and pill live',
        (tester) async {
      await _pumpHome(tester);

      // First card done: "2 tasks due" -> "1 task due", pill follows.
      await _scrollTo(find.byKey(const Key('care-done-monstera-water')),
          tester);
      await tester.tap(find.byKey(const Key('care-done-monstera-water')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('1 task due'), findsOneWidget);
      expect(find.text('2 tasks due'), findsNothing);
      expect(find.text('1 Remaining'), findsOneWidget);

      // Second card done: empty state copy takes over.
      await _scrollTo(find.byKey(const Key('care-done-snake-fertilize')),
          tester);
      await tester.tap(find.byKey(const Key('care-done-snake-fertilize')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('All caught up'), findsOneWidget);
      expect(find.text('All Done'), findsOneWidget);
    });

    testWidgets('wishlist heart fills and empties per product',
        (tester) async {
      await _pumpHome(tester);

      // Bring the carousel's first card on stage (builder builds lazily).
      await _scrollTo(find.text(r'$45.00'), tester);

      Finder fiddleHeartIcon(IconData icon) => find.descendant(
            of: find.byKey(const Key('wishlist-fiddle-leaf-fig')),
            matching: find.byIcon(icon),
          );

      expect(fiddleHeartIcon(Icons.favorite_border), findsOneWidget);
      expect(fiddleHeartIcon(Icons.favorite), findsNothing);

      await tester.tap(find.byKey(const Key('wishlist-fiddle-leaf-fig')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(fiddleHeartIcon(Icons.favorite), findsOneWidget);
      expect(fiddleHeartIcon(Icons.favorite_border), findsNothing);

      // Second tap empties it again.
      await tester.tap(find.byKey(const Key('wishlist-fiddle-leaf-fig')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(fiddleHeartIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('add to cart bumps the header badge and confirms via snackbar',
        (tester) async {
      await _pumpHome(tester);

      await _scrollTo(find.text(r'$45.00'), tester);
      await tester.tap(find.byKey(const Key('add-cart-fiddle-leaf-fig')));
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byKey(const Key('header-cart')),
          matching: find.text('3'),
        ),
        findsOneWidget,
        reason: 'seeded badge 2 + one tap = 3, derived from the controller',
      );
      expect(find.text('Fiddle Leaf Fig added to your cart.'), findsOneWidget);
    });

    testWidgets('"Scan My Plant" fires the cross-tab callback', (tester) async {
      int scanCalls = 0;
      await _pumpHome(
        tester,
        onOpenAiDoctor: () => scanCalls++,
      );

      await _scrollTo(find.byKey(const Key('scan-my-plant')), tester);
      await tester.tap(find.byKey(const Key('scan-my-plant')));
      await tester.pump(const Duration(milliseconds: 100));

      expect(scanCalls, 1,
          reason: 'the shell wires this callback to the AI Doctor tab');
    });

    testWidgets('header bell is an honest module stub', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.byKey(const Key('header-bell')));
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('Notifications ships with its own feature module.'),
        findsOneWidget,
      );
    });
  });
}
