// Widget tests for the app tab shell (`HomeShellScreen`).
//
// The shell owns the floating bottom nav and an IndexedStack of the five real
// feature modules. Contract under test:
//   * it boots on tab 0 (the Home dashboard),
//   * tapping a destination switches the active stack index and paints the
//     matching module,
//   * every tab stays mounted when another one is selected,
//   * cross-tab wires: "Scan My Plant" -> AI Doctor and "See All" / the header
//     cart -> Store.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/core/widgets/sp_bottom_nav_bar.dart';
import 'package:smart_planet/features/ai_doctor/ai_doctor.dart';
import 'package:smart_planet/features/my_garden/my_garden_screen.dart';
import 'package:smart_planet/features/prifile/profile_screen.dart';
import 'package:smart_planet/features/shell/presentation/screens/home_shell_screen.dart';
import 'package:smart_planet/features/store/presentation/screens/store_screen.dart';
import 'package:smart_planet/l10n/generated/app_localizations.dart';

IndexedStack _stackOf(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack));

Finder _nav(Finder child) => find.descendant(
      of: find.byType(SpBottomNavBar),
      matching: child,
    );

Future<void> _pumpShell(WidgetTester tester) async {
  // Mobile surface so the shell renders its bottom navigation (the wide
  // layout takes over at 800 logical pixels).
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(
        home: HomeShellScreen(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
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

      expect(_stackOf(tester).index, 0);
      expect(find.text('Good morning,\nElena'), findsOneWidget);
      expect(find.text('2 tasks due'), findsOneWidget);
      expect(find.text("Today's Plant Care"), findsOneWidget);
    });

    testWidgets('tapping a destination switches the active tab',
        (tester) async {
      await _pumpShell(tester);

      await tester.tap(_nav(find.text('Store')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);
      expect(find.byType(StoreScreen), findsOneWidget);

      await tester.tap(_nav(find.text('AI Doctor')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 2);
      expect(find.byType(AiDoctorScreen), findsOneWidget);

      await tester.tap(_nav(find.text('My Garden')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 3);
      expect(find.byType(MyGardenScreen), findsOneWidget);

      await tester.tap(_nav(find.text('Profile')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 4);
      expect(find.byType(ProfileScreen), findsOneWidget);

      await tester.tap(_nav(find.byIcon(Icons.home_outlined)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 0);
      expect(find.text('Good morning,\nElena'), findsOneWidget);
    });

    testWidgets('IndexedStack keeps all five tab bodies alive', (tester) async {
      await _pumpShell(tester);

      expect(_stackOf(tester).children, hasLength(5));
      expect(
        find.byType(StoreScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(AiDoctorScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(MyGardenScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(ProfileScreen, skipOffstage: false),
        findsOneWidget,
      );

      await tester.tap(_nav(find.text('Profile')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 4);
      expect(
        find.text('Good morning,\nElena', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('"Scan My Plant" switches the shell to AI Doctor',
        (tester) async {
      await _pumpShell(tester);

      await _scrollTo(find.byKey(const Key('scan-my-plant')), tester);
      await tester.tap(find.byKey(const Key('scan-my-plant')));
      await tester.pump(const Duration(milliseconds: 100));

      expect(_stackOf(tester).index, 2);
      expect(find.byType(AiDoctorScreen), findsOneWidget);
    });

    testWidgets('"See All" and the header cart open the Store tab',
        (tester) async {
      await _pumpShell(tester);

      await _scrollTo(find.byKey(const Key('see-all')), tester);
      await tester.tap(find.byKey(const Key('see-all')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);
      expect(find.byType(StoreScreen), findsOneWidget);

      await tester.tap(_nav(find.byIcon(Icons.home_outlined)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1600));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.byKey(const Key('header-cart')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stackOf(tester).index, 1);
    });

    testWidgets('wide layout swaps the bottom bar for the sidebar',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: HomeShellScreen(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(SpBottomNavBar), findsNothing);
      final sidebar = find.byKey(const Key('shell-sidebar'));
      expect(sidebar, findsOneWidget);
      for (final label in [
        'Home',
        'Store',
        'AI Doctor',
        'My Garden',
        'Profile'
      ]) {
        expect(
          find.descendant(of: sidebar, matching: find.text(label)),
          findsOneWidget,
        );
      }
    });
  });
}
