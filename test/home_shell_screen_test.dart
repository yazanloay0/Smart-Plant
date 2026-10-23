// Widget tests for the app tab shell (`HomeShellScreen`).
//
// The shell owns the floating bottom nav and an IndexedStack of tab bodies.
// Contract under test (v1.10):
//   * tabs 0 (Home dashboard) and 1 (Store marketplace) are REAL modules,
//   * tapping a destination switches IndexedStack.index,
//   * every tab stays alive inside the stack (no rebuilds on switch),
//   * cross-tab wires: "Scan My Plant" -> AI Doctor (index 2) and the home
//     screen's "See All" / cart -> Store (index 1).
//
// Finder hygiene: several labels ('Store', 'Home', the bag icon) appear in
// BOTH the nav bar and the real tab screens now, so every nav tap is scoped
// to the SpBottomNavBar subtree. Pump beats are fixed - never pumpAndSettle.
//
// Run with: flutter test test/home_shell_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/core/widgets/sp_bottom_nav_bar.dart';
import 'package:smart_planet/features/shell/presentation/screens/home_shell_screen.dart';

IndexedStack _stackOf(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack));

/// Scope a finder to the floating nav bar subtree.
Finder _nav(Finder child) => find.descendant(
      of: find.byType(SpBottomNavBar),
      matching: child,
    );

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(child: MaterialApp(home: HomeShellScreen())),
  );
  // Fixed beat: lets the dashboards' first frames + image errorBuilders settle.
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
  group('HomeShellScreen', () {
    testWidgets('boots on tab 0 with the real home dashboard', (tester) async {
      await _pumpShell(tester);

      // The IndexedStack opens on the dashboard, not the placeholder copy.
      expect(_stackOf(tester).index, 0);
      expect(find.text('Good morning,\nElena'), findsOneWidget);
      expect(find.text('2 tasks due'), findsOneWidget,
          reason: 'the greeting chip derives from homeControllerProvider');
      expect(find.text("Today's Plant Care"), findsOneWidget);

      // Sanity: neither real tab renders the placeholder copy anymore.
      expect(
        find.text('Home - coming from its own feature module'),
        findsNothing,
      );
      expect(
        find.text('Store - coming from its own feature module'),
        findsNothing,
      );
    });

    testWidgets('tapping a destination switches the active tab',
        (tester) async {
      await _pumpShell(tester);

      // Nav taps are scoped: 'Store' and the bag icon also exist inside the
      // real Store screen (breadcrumb + cart garnishes).
      await tester.tap(_nav(find.text('Store')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);
      expect(find.text('CURATED MARKETPLACE'), findsOneWidget,
          reason: 'the Store marketplace renders inside the shell');

      await tester.tap(_nav(find.text('My Garden')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 3);

      // Home is tapped by scoped icon: the dashboard header also renders a
      // 'Home' breadcrumb with the same outlined home glyph.
      await tester.tap(_nav(find.byIcon(Icons.home_outlined)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 0);
      expect(find.text('Good morning,\nElena'), findsOneWidget);
    });

    testWidgets('IndexedStack keeps all five tab bodies alive', (tester) async {
      await _pumpShell(tester);

      // Two real modules + three module placeholders, all built once.
      expect(_stackOf(tester).children, hasLength(5));
      expect(
        find.text('AI Doctor - coming from its own feature module'),
        findsOneWidget,
      );
      expect(
        find.text('My Garden - coming from its own feature module'),
        findsOneWidget,
      );
      expect(
        find.text('Profile - coming from its own feature module'),
        findsOneWidget,
      );
      expect(find.text('Find Your Plant'), findsOneWidget,
          reason: 'the Store marketplace stays mounted in the stack');

      // Switching away and back keeps the stack intact (state preservation
      // is the whole point of IndexedStack here).
      await tester.tap(_nav(find.text('Profile')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Good morning,\nElena'), findsOneWidget,
          reason: 'the dashboard stays mounted in the stack, just unpainted');
      expect(_stackOf(tester).index, 4);
    });

    testWidgets('"Scan My Plant" is real cross-tab navigation to AI Doctor',
        (tester) async {
      await _pumpShell(tester);

      // The CTA sits mid-dashboard; on the 800x600 test surface it starts
      // below the fold, so scroll it into view on the main vertical list.
      await _scrollTo(find.byKey(const Key('scan-my-plant')), tester);

      await tester.tap(find.byKey(const Key('scan-my-plant')));
      await tester.pump(const Duration(milliseconds: 100));

      // Destination index 2 = AI Doctor in SpBottomNavBar.destinations.
      expect(_stackOf(tester).index, 2);
    });

    testWidgets('home "See All" and cart button are real wires to Store',
        (tester) async {
      await _pumpShell(tester);

      // The recommended section's "See All" lands on the Store tab.
      await _scrollTo(find.byKey(const Key('see-all')), tester);
      await tester.tap(find.byKey(const Key('see-all')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);

      // Back home, the header bag button opens the Store tab as well.
      await tester.tap(_nav(find.byIcon(Icons.home_outlined)));
      await tester.pump(const Duration(milliseconds: 100));

      // The "See All" scroll left the header off-screen; drag the dashboard
      // back to the top before tapping the header bag.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1600));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.byKey(const Key('header-cart')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);
    });
  });
}
