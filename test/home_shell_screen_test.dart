import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planet/features/shell/presentation/screens/home_shell_screen.dart';

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(
        home: HomeShellScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

int? _stackIndex(WidgetTester tester) {
  return tester
      .widget<IndexedStack>(
        find.byType(IndexedStack),
      )
      .index;
}

void main() {
  testWidgets('opens on the Home dashboard by default', (tester) async {
    await _pumpShell(tester);

    expect(find.text('Good morning,\nElena'), findsOneWidget);
    expect(_stackIndex(tester), 0);
  });

  testWidgets('tapping Store switches to tab 1', (tester) async {
    await _pumpShell(tester);

    await tester.tap(find.text('Store').first);
    await tester.pumpAndSettle();

    expect(_stackIndex(tester), 1);
  });

  testWidgets('tapping My Garden switches to tab 3', (tester) async {
    await _pumpShell(tester);

    await tester.tap(find.text('My Garden').first);
    await tester.pumpAndSettle();

    expect(_stackIndex(tester), 3);
  });

  testWidgets('IndexedStack retains all five tab children', (tester) async {
    await _pumpShell(tester);

    final stack = tester.widget<IndexedStack>(
      find.byType(IndexedStack),
    );

    expect(stack.children.length, 5);
    expect(_stackIndex(tester), 0);
  });

  testWidgets('Scan My Plant opens the AI Doctor tab', (tester) async {
    await _pumpShell(tester);

    await tester.scrollUntilVisible(
      find.byKey(const Key('scan-my-plant')),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.byKey(const Key('scan-my-plant')));
    await tester.pumpAndSettle();

    expect(_stackIndex(tester), 2);
  });
}
