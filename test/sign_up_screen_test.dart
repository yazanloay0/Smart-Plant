// Widget tests for the sign-up screen (`smart_planet_sign_up`, v1.7).
//
// Same two disciplines documented in sign_in_screen_test.dart:
//
// 1. Fixed time beats instead of `pumpAndSettle()` — the strength meter and
//    CTA morph carry animations, and a future infinite animation must not be
//    able to hang this suite.
// 2. The card sits inside a SingleChildScrollView; on the 800x600 test
//    surface the CTA is below the fold, so `tester.tap` needs a
//    scrollUntilVisible first or the tap silently lands on nothing.
//
// Run with: flutter test test/sign_up_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_up_screen.dart';

/// Minimal navigation graph: the screen under test + a probe at /home so the
/// success pushReplacement has somewhere observable to land.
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
    ProviderScope(
      child: MaterialApp.router(routerConfig: _testRouter()),
    ),
  );
  // Fixed beat instead of pumpAndSettle — see the file-top note. The SVG
  // logos finish decoding within this window.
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

      // Hero (circle emblem + headline + one-line subtitle)
      expect(find.byIcon(Icons.local_florist), findsOneWidget);
      expect(find.text('Join the green side'), findsOneWidget);
      expect(
        find.text('Create your Smart Planet account and start growing today.'),
        findsOneWidget,
      );
      // Card — socials first, then form (Stitch sign-up order)
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('OR'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.textContaining('I agree to the'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget); // idle CTA label
      // Footer
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('clearing the name shows the validation error on submit',
        (tester) async {
      await _pumpSignUp(tester);

      // Field 0 = name, 1 = email, 2 = password (top-to-bottom in the card).
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Enter your full name.'), findsOneWidget);
      // The choreography must not start from a failed validation:
      expect(find.text('Growing your account...'), findsNothing);
    });

    testWidgets('strength meter follows the password, eye flips obfuscation',
        (tester) async {
      await _pumpSignUp(tester);

      TextField passwordField() =>
          tester.widget<TextField>(find.byType(TextField).at(2));
      expect(passwordField().obscureText, isTrue); // seeded state = dots

      // Weak: 3 chars, single class.
      await tester.enterText(find.byType(TextField).at(2), 'abc');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Weak'), findsOneWidget);

      // Strong: 13 chars, 4 character classes.
      await tester.enterText(find.byType(TextField).at(2), 'Password1!xyz');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Strong'), findsOneWidget);
      expect(find.text('Weak'), findsNothing);

      // Eye toggle still works after typing.
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump(const Duration(milliseconds: 100));
      expect(passwordField().obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('valid form runs the 3-phase CTA then lands on /home',
        (tester) async {
      await _pumpSignUp(tester);

      // Seeded name/email are valid; only the password is empty on purpose.
      await tester.enterText(
        find.byType(TextField).at(2),
        'BotanicaBloom2024',
      );
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));

      // Phase 1 — "network" beat (controller waits 1.2 s).
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Growing your account...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Phase 2 — success beat (listener also schedules the 0.9 s hop).
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Welcome, Elena!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Phase 3 — pushReplacement('/home') fired during the 0.9 s window.
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump(const Duration(milliseconds: 200)); // settle route swap
      expect(find.text('HOME-PROBE'), findsOneWidget);
      expect(find.text('Create Account'), findsNothing); // stack was replaced
    });
  });
}
