// Widget tests for the sign-up screen (Stitch smart_planet_sign_up).
//
// Conventions shared with sign_in_screen_test.dart:
//   * fixed pump beats instead of pumpAndSettle (robust against any future
//     ambient animation),
//   * the CTA is below the fold on the 800x600 test surface, so taps need a
//     scrollUntilVisible first,
//   * a _testRouter with a HOME-PROBE at /home observes the success hop.
//
// Run with: flutter test test/sign_up_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_up_screen.dart';

/// The screen under test at /sign-up + a probe at /home so the success
/// pushReplacement has somewhere observable to land.
GoRouter _testRouter() {
  return GoRouter(
    initialLocation: AppRoutes.signUp,
    routes: [
      GoRoute(
        path: AppRoutes.signUp,
        builder: (_, __) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('HOME-PROBE'))),
      ),
    ],
  );
}

Future<void> _pumpSignUp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(child: MaterialApp.router(routerConfig: _testRouter())),
  );
  // Fixed beat - the SVG social logos decode within this window.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _scrollToCta(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Create Account'),
    160,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('SignUpScreen', () {
    testWidgets('renders every section of the Stitch design', (tester) async {
      await _pumpSignUp(tester);

      // Hero.
      expect(find.text('Join the green side'), findsOneWidget);
      expect(
        find.text('Create your Smart Planet account and start growing today.'),
        findsOneWidget,
      );
      // Identity providers come FIRST (mock order), then the form card.
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('I agree to the '), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      // CTA in its idle phase + footer.
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('typing drives the live password-strength meter',
        (tester) async {
      await _pumpSignUp(tester);

      // Field order: 0 = name, 1 = email, 2 = password.
      final Finder passwordField = find.byType(TextField).at(2);

      // Empty password -> no meter label at all.
      expect(find.text('Weak'), findsNothing);

      await tester.enterText(passwordField, 'abc');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Weak'), findsOneWidget);

      await tester.enterText(passwordField, 'Abcdefgh123!x');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Strong'), findsOneWidget);
      expect(find.text('Weak'), findsNothing);
    });

    testWidgets('clearing the name blocks submit with the name error',
        (tester) async {
      await _pumpSignUp(tester);

      // Seeded persona is valid except the password - wipe the name too so
      // the FIRST validation branch fires.
      await tester.enterText(find.byType(TextField).at(0), '');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Enter your full name.'), findsOneWidget);
      // A failed validation must never start the choreography.
      expect(find.text('Growing your account...'), findsNothing);
    });

    testWidgets('valid form runs the 3-phase CTA then lands on /home',
        (tester) async {
      await _pumpSignUp(tester);

      // Seeded persona (Elena Rossi) + one strong password = valid form.
      await tester.enterText(find.byType(TextField).at(2), 'PlantMom42!');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));

      // Phase 1 - submit beat (controller waits 1.2 s).
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Growing your account...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Phase 2 - success beat (the 0.9 s navigation window opens here).
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Welcome, Elena!'), findsOneWidget);

      // Phase 3 - pushReplacement('/home') fired inside that window.
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump(const Duration(milliseconds: 200)); // settle swap
      expect(find.text('HOME-PROBE'), findsOneWidget);
      expect(find.text('Create Account'), findsNothing);
    });
  });
}
