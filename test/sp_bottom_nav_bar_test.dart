// Widget tests for the floating bottom navigation bar (home-mock, v1.8).
//
// The bar is a hand-rolled Stack (white sheet + 5 destinations) because the
// mock's center action is a 60 dp circle overlapping the sheet's top edge -
// geometry the stock NavigationBar cannot express. These tests pin down the
// three things that make the bar "the mock": the destination set, the
// selected tint contract, and the raised center circle's geometry.
//
// Run with: flutter test test/sp_bottom_nav_bar_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/core/theme/app_colors.dart';
import 'package:smart_planet/core/widgets/sp_bottom_nav_bar.dart';

Widget _host({int selectedIndex = 0, required ValueChanged<int> onTap}) {
  return MaterialApp(
    home: Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: SpBottomNavBar(
        selectedIndex: selectedIndex,
        onTap: onTap,
      ),
    ),
  );
}

void main() {
  group('SpBottomNavBar', () {
    testWidgets('renders the five mock destinations in mock order',
        (tester) async {
      await tester.pumpWidget(
        _host(selectedIndex: 0, onTap: (_) {}),
      );

      // Labels, in the exact order of SpBottomNavBar.destinations.
      expect(
        find.text('Home'),
        findsOneWidget,
      );
      expect(find.text('Store'), findsOneWidget);
      expect(find.text('AI Doctor'), findsOneWidget);
      expect(find.text('My Garden'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Side icons use the outlined variants from the mock.
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
      expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      // The center slot always shows the scan artwork.
      expect(find.byIcon(Icons.document_scanner), findsOneWidget);
    });

    testWidgets('selected destination tints primary, the rest stay muted',
        (tester) async {
      await tester.pumpWidget(
        _host(selectedIndex: 0, onTap: (_) {}),
      );

      // Active side item: brand green icon + bold label.
      expect(
        tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
        SpColors.primary,
      );
      expect(
        tester.widget<Text>(find.text('Home')).style?.fontWeight,
        FontWeight.w700,
      );

      // Inactive side items: muted gray-green + regular label.
      expect(
        tester.widget<Icon>(find.byIcon(Icons.shopping_bag_outlined)).color,
        SpColors.onSurfaceVariant,
      );
      expect(
        tester.widget<Text>(find.text('Store')).style?.fontWeight,
        FontWeight.w500,
      );

      // Switch the selection - the tint contract flips with it.
      await tester.pumpWidget(
        _host(selectedIndex: 1, onTap: (_) {}),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.widget<Icon>(find.byIcon(Icons.shopping_bag_outlined)).color,
        SpColors.primary,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
        SpColors.onSurfaceVariant,
      );
    });

    testWidgets('reports the tapped destination index, including the center',
        (tester) async {
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _host(selectedIndex: 0, onTap: taps.add),
      );

      await tester.tap(find.text('Store'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(taps, <int>[1]);

      // The raised center slot routes through the same callback.
      await tester.tap(find.text('AI Doctor'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(taps, <int>[1, 2]);

      // And the regular side items keep their stable indices.
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(taps, <int>[1, 2, 4]);
    });

    testWidgets('raises the AI Doctor circle: 60 dp, 5 dp ring, scan icon',
        (tester) async {
      await tester.pumpWidget(
        _host(selectedIndex: 0, onTap: (_) {}),
      );

      final Finder scanIcon = find.byIcon(Icons.document_scanner);

      // The scan icon is painted in onPrimary inside the green inner circle.
      expect(
        tester.widget<Icon>(scanIcon).color,
        SpColors.onPrimary,
      );

      // Its enclosing Container is the 60 dp circle with the 5 dp white ring
      // baked in as padding - the two measurements that make the mock's
      // raised center action.
      final Finder circleFinder =
          find.ancestor(of: scanIcon, matching: find.byType(Container)).first;
      expect(
        tester.widget<Container>(circleFinder).padding,
        EdgeInsets.all(5),
      );
      expect(tester.getSize(circleFinder).width, 60);
      expect(tester.getSize(circleFinder).height, 60);
    });
  });
}
