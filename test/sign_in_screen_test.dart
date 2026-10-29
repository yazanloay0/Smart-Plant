// Widget tests for the sign-in screen (`smart_planet_sign_in`, simplified to
// the user's Figma mock in v1.6).
//
// Two notes this file documents for future screens:
//
// 1. This suite pumps fixed time beats instead of `pumpAndSettle()`. The
//    v1.0-v1.5 screen had an infinitely repeating pulsing telemetry dot that
//    made pumpAndSettle hang forever; v1.6 removed that chip, but fixed beats
//    stay robust - a future ambient animation can't silently break the suite.
// 2. The card sits inside a SingleChildScrollView; on the 800x600 test
//    surface the CTA is below the fold, so `tester.tap` needs a
//    scrollUntilVisible first or the tap silently lands on nothing.
//
// Run with: flutter test test/sign_in_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_in_screen.dart';

/// Minimal navigation graph: the screen under test + a probe at /home so the
/// success pushReplacement has somewhere observable to land.
GoRouter _testRouter() {
  return GoRouter(
    initialLocation: AppRoutes.signIn,
    routes: [
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, __) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('HOME-PROBE'))),
      ),
    ],
  );
}

Future<void> _pumpSignIn(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(routerConfig: _testRouter()),
    ),
  );
  // Fixed beat instead of pumpAndSettle - see the file-top note. The SVG
  // logos and images finish decoding within this window.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _scrollToCta(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Sign In'),
    160,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('SignInScreen', () {
    testWidgets('renders every section of the Stitch design', (tester) async {
      await _pumpSignIn(tester);

      // Hero (mock v1.6: circle logo placeholder + headline)
      expect(find.byIcon(Icons.local_florist), findsOneWidget);
      expect(find.text("Let's Get Started!"), findsOneWidget);
      // Card
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Remember me'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget); // idle CTA label
      expect(find.text('OR SIGN IN WITH'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      // Footer
      expect(find.text("Don't have an account?"), findsOneWidget);
      expect(find.text('Sign up'), findsOneWidget);
    });

    testWidgets('clearing the email shows the validation error on submit',
        (tester) async {
      await _pumpSignIn(tester);

      // Field 0 = email, field 1 = password (top-to-bottom in the card).
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Enter a valid email address, e.g. name@example.com.'),
        findsOneWidget,
      );
      // The choreography must not start from a failed validation:
      expect(find.text('Connecting to Greenhouse...'), findsNothing);
    });

    testWidgets('eye toggle flips password obfuscation', (tester) async {
      await _pumpSignIn(tester);

      TextField passwordField() =>
          tester.widget<TextField>(find.byType(TextField).at(1));
      expect(passwordField().obscureText, isTrue); // seeded state = dots

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump(const Duration(milliseconds: 100));

      expect(passwordField().obscureText, isFalse);
      // And the icon swapped to the "hidden" variant:
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('valid credentials run the 3-phase CTA then land on /home',
        (tester) async {
      await _pumpSignIn(tester);

      // Seeded form = valid mock credentials, so a single tap starts it.
      await _scrollToCta(tester);
      await tester.tap(find.text('Sign In'));

      // Phase 1 - "network" beat (controller waits 1.2 s).
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Connecting to Greenhouse...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Phase 2 - success beat (listener also schedules the 0.9 s hop).
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Welcome, Elena!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Phase 3 - wait for navigation and finish the route transition.
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.text('HOME-PROBE'), findsOneWidget);
      expect(find.byType(SignInScreen), findsNothing);
      expect(find.text('Sign In'), findsNothing);
    });
  });
}
