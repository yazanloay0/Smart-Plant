// Widget tests for `HomeScreen` - the home dashboard (v1.9), ported from the
// Stitch `smart_planet_home_dashboard` mock.
//
// Conventions kept from the auth-screen tests: fixed pump beats instead of
// blind pumpAndSettle loops, Keys for the tappable targets (the widgets are
// below the fold in a tall scroll view), and `ensureVisible` before taps.
//
// Run with: flutter test test/home_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/home/presentation/screens/home_screen.dart';

Future<void> _pumpHome(
  WidgetTester tester, {
  VoidCallback? onOpenAiDoctor,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: HomeScreen(onOpenAiDoctor: onOpenAiDoctor),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tapAfterReveal(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pump();
  await tester.tap(find.byKey(key));
  await tester.pump();
}

void main() {
  group('HomeScreen - render map', () {
    testWidgets('renders every section of the mock', (tester) async {
      await _pumpHome(tester);

      // Header.
      expect(find.text('Smart Planet'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // cart badge, seeded

      // Greeting + live chip + subtitle.
      expect(find.text('Good morning,\nElena'), findsOneWidget);
      expect(find.text('2 tasks due'), findsOneWidget);
      expect(
        find.text("Let's keep your 6 plants happy and thriving today."),
        findsOneWidget,
      );

      // Telemetry snapshot cards.
      expect(find.text('Moisture'), findsOneWidget);
      expect(find.text('64%'), findsOneWidget);
      expect(find.text('Exposure'), findsOneWidget);
      expect(find.text('Optimum'), findsOneWidget);
      expect(find.text('Room Temp'), findsOneWidget);
      expect(find.text('22\u00B0C'), findsOneWidget);

      // Today's Plant Care.
      expect(find.text("Today's Plant Care"), findsOneWidget);
      expect(find.text('2 Remaining'), findsOneWidget);
      expect(find.text('Monstera Deliciosa'), findsOneWidget);
      expect(find.text('Needs Water'), findsOneWidget);
      expect(find.text('Water (350ml)'), findsOneWidget);
      expect(find.text('10:00 AM'), findsOneWidget);
      expect(find.text('Snake Plant Laurentii'), findsOneWidget);
      expect(find.text('Fertilize'), findsOneWidget);
      expect(find.text('Organic Fertilizer'), findsOneWidget);
      expect(find.text('2:00 PM'), findsOneWidget);

      // Smart Telemetry / AI Doctor teaser.
      expect(find.text('Smart Telemetry'), findsOneWidget);
      expect(find.text('98% Accuracy'), findsOneWidget);
      expect(
        find.text('Is your plant feeling sick or drooping?'),
        findsOneWidget,
      );
      expect(find.text('Scan My Plant'), findsOneWidget);

      // Recommended carousel (all three cards fit the test viewport).
      expect(find.text('Recommended For Your Home'), findsOneWidget);
      expect(find.text('Fiddle Leaf Fig'), findsOneWidget);
      expect(find.text('\$45.00'), findsOneWidget);
      expect(find.text('Calathea Orbifolia'), findsOneWidget);
      expect(find.text('\$32.00'), findsOneWidget);
      expect(find.text('Olive Tree'), findsOneWidget);
      expect(find.text('\$68.00'), findsOneWidget);

      // Services + seasonal tip.
      expect(find.text('Certified Pros'), findsOneWidget);
      expect(find.text('Need professional garden care?'), findsOneWidget);
      expect(find.text('Explore Services'), findsOneWidget);
      expect(find.text('SEASONAL TIP'), findsOneWidget);
      expect(find.text('Spring Awakening'), findsOneWidget);
    });
  });

  group('HomeScreen - care task toggles', () {
    testWidgets('tapping the round check recounts the pills live',
        (tester) async {
      await _pumpHome(tester);

      await _tapAfterReveal(tester, const Key('care-done-monstera-water'));
      expect(find.text('1 Remaining'), findsOneWidget);
      expect(find.text('1 task due'), findsOneWidget);

      await _tapAfterReveal(tester, const Key('care-done-snake-fertilize'));
      expect(find.text('All Done'), findsOneWidget);
      expect(find.text('All caught up'), findsOneWidget);

      // Un-toggle brings the counter back.
      await _tapAfterReveal(tester, const Key('care-done-monstera-water'));
      expect(find.text('1 Remaining'), findsOneWidget);
    });
  });

  group('HomeScreen - wishlist hearts', () {
    testWidgets('heart fills red on tap and empties on second tap',
        (tester) async {
      await _pumpHome(tester);

      const fiddleHeart = Key('wishlist-fiddle-leaf-fig');
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.favorite_border), findsNWidgets(3));

      await _tapAfterReveal(tester, fiddleHeart);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

      await _tapAfterReveal(tester, fiddleHeart);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });
  });

  group('HomeScreen - add to cart', () {
    testWidgets('plus button bumps the header badge and confirms',
        (tester) async {
      await _pumpHome(tester);

      await _tapAfterReveal(
        tester,
        const Key('add-cart-calathea-orbifolia'),
      );

      expect(find.text('3'), findsOneWidget); // badge went 2 -> 3
      expect(
        find.text('Calathea Orbifolia added to your cart.'),
        findsOneWidget,
      );
    });
  });

  group('HomeScreen - scan CTA', () {
    testWidgets('"Scan My Plant" fires the AI Doctor callback',
        (tester) async {
      bool scanned = false;
      await _pumpHome(
        tester,
        onOpenAiDoctor: () => scanned = true,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('scan-my-plant')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('scan-my-plant')));
      await tester.pump();

      expect(scanned, isTrue);
    });
  });

  group('HomeScreen - module stubs', () {
    testWidgets('header bell answers with the honest stub snackbar',
        (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.byKey(const Key('header-bell')));
      await tester.pump();

      expect(
        find.text('Notifications ships with its own feature module.'),
        findsOneWidget,
      );
    });
  });
}
