// Widget tests for `SpBottomNavBar` - the floating tab bar ported from the
// home mock (Home | Store | AI Doctor | My Garden | Profile).
//
// Coverage: all five destinations render, active/inactive tinting follows the
// mock (brand green vs muted gray-green), tap indices are reported correctly,
// and the center AI Doctor slot really is the raised green circle.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planet/core/theme/app_colors.dart';
import 'package:smart_planet/core/widgets/sp_bottom_nav_bar.dart';

Widget _host({required int selected, required ValueChanged<int> onTap}) {
  return MaterialApp(
    home: Scaffold(
      body: const SizedBox.shrink(),
      bottomNavigationBar:
          SpBottomNavBar(selectedIndex: selected, onTap: onTap),
    ),
  );
}

void main() {
  testWidgets('renders all five destinations from the mock', (tester) async {
    await tester.pumpWidget(_host(selected: 0, onTap: (_) {}));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Store'), findsOneWidget);
    expect(find.text('AI Doctor'), findsOneWidget);
    expect(find.text('My Garden'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('active destination is brand green, inactive gray-green',
      (tester) async {
    await tester.pumpWidget(_host(selected: 0, onTap: (_) {}));

    expect(
      tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
      SpColors.primary,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.shopping_bag_outlined)).color,
      SpColors.onSurfaceVariant,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.eco_outlined)).color,
      SpColors.onSurfaceVariant,
    );
  });

  testWidgets('tapping a destination reports its index', (tester) async {
    var tapped = -1;
    await tester.pumpWidget(_host(selected: 0, onTap: (i) => tapped = i));

    await tester.tap(find.text('My Garden'));
    expect(tapped, 3);

    await tester.tap(find.text('AI Doctor'));
    expect(tapped, 2);

    await tester.tap(find.text('Store'));
    expect(tapped, 1);
  });

  testWidgets('AI Doctor slot is the raised white-ringed green circle',
      (tester) async {
    await tester.pumpWidget(_host(selected: 2, onTap: (_) {}));

    // The dark-green inner circle exists exactly once...
    final greenCircle = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == SpColors.primaryContainer &&
          (w.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(greenCircle, findsOneWidget);

    // ...its scan icon is white...
    expect(
      tester.widget<Icon>(find.byIcon(Icons.document_scanner)).color,
      SpColors.onPrimary,
    );

    // ...and the label underneath reads "AI Doctor".
    expect(find.text('AI Doctor'), findsOneWidget);
  });
}
