// Widget tests for `HomeShellScreen` - the tab shell that hosts the floating
// bottom navigation bar and, since v1.9, the REAL home dashboard as tab 0.
//
// Coverage: opens on the dashboard, nav taps switch tabs (asserted on the
// IndexedStack index, not just findability), every tab body stays alive in the
// tree, and the dashboard's "Scan My Plant" CTA flips the shell to the AI
// Doctor tab - the first real cross-tab wire.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planet/features/shell/presentation/screens/home_shell_screen.dart';
import 'package:smart_planet/l10n/generated/app_localizations.dart';

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
<<<<<<< Updated upstream
    const ProviderScope(child: MaterialApp(home: HomeShellScreen())),
=======
    const ProviderScope(
      child: MaterialApp(
        home: HomeShellScreen(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
>>>>>>> Stashed changes
  );
  await tester.pumpAndSettle();
}

int? _stackIndex(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack)).index;

void main() {
  testWidgets('opens on the real Home dashboard by default', (tester) async {
    await _pumpShell(tester);

    expect(find.text('Good morning,\nElena'), findsOneWidget);
    expect(_stackIndex(tester), 0);
    // "Home" renders twice: header breadcrumb + nav label.
    expect(find.text('Home'), findsNWidgets(2));
    expect(find.text('AI Doctor'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('tapping destinations switches the visible tab', (tester) async {
    await _pumpShell(tester);

    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();
    expect(find.text('Store - coming from its own feature module'),
        findsOneWidget);
    expect(_stackIndex(tester), 1);

    await tester.tap(find.text('My Garden'));
    await tester.pumpAndSettle();
    expect(find.text('My Garden - coming from its own feature module'),
        findsOneWidget);
    expect(_stackIndex(tester), 3);
  });

  testWidgets('IndexedStack keeps every tab body alive in the tree',
      (tester) async {
    await _pumpShell(tester);

    // The dashboard plus all four placeholders exist offstage too - that is
    // the point of IndexedStack: switching tabs never rebuilds or resets them.
    expect(find.text('Good morning,\nElena'), findsOneWidget);
    for (final tab in ['Store', 'AI Doctor', 'My Garden', 'Profile']) {
      expect(
        find.text('$tab - coming from its own feature module'),
        findsOneWidget,
      );
    }
  });

  testWidgets('"Scan My Plant" flips the shell to the AI Doctor tab',
      (tester) async {
    await _pumpShell(tester);

    await tester.scrollUntilVisible(
      find.byKey(const Key('scan-my-plant')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('scan-my-plant')));
    await tester.pumpAndSettle();

    expect(_stackIndex(tester), 2);
    expect(find.text('AI Doctor - coming from its own feature module'),
        findsOneWidget);
  });
}
