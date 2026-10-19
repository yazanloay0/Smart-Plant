// Widget tests for `HomeShellScreen` — the tab shell that hosts the floating
// bottom navigation bar from the home mock.
//
// Coverage: opens on the Home tab, nav taps switch tab bodies, and the
// IndexedStack keeps all five tab bodies alive (state preservation by design).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planet/features/shell/presentation/screens/home_shell_screen.dart';

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: HomeShellScreen()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the Home tab by default', (tester) async {
    await _pumpShell(tester);

    expect(find.text('Home — coming from its own feature module'),
        findsOneWidget);
    // The nav bar itself is present with all five labels.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('AI Doctor'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('tapping destinations switches the visible tab', (tester) async {
    await _pumpShell(tester);

    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();
    expect(find.text('Store — coming from its own feature module'),
        findsOneWidget);

    await tester.tap(find.text('AI Doctor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Doctor — coming from its own feature module'),
        findsOneWidget);

    await tester.tap(find.text('My Garden'));
    await tester.pumpAndSettle();
    expect(find.text('My Garden — coming from its own feature module'),
        findsOneWidget);
  });

  testWidgets('IndexedStack keeps every tab body alive in the tree',
      (tester) async {
    await _pumpShell(tester);

    // All five placeholders exist offstage too — that is the point of
    // IndexedStack: switching tabs never rebuilds or resets them.
    for (final tab in ['Home', 'Store', 'AI Doctor', 'My Garden', 'Profile']) {
      expect(
        find.text('$tab — coming from its own feature module'),
        findsOneWidget,
      );
    }
  });
}
