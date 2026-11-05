<<<<<<< Updated upstream
// Widget tests for the sign-up screen (`smart_planet_sign_up`, v1.7 -
// backfilled in v1.8 so the release notes' coverage is real).
//
// Same two conventions as sign_in_screen_test.dart:
//
// 1. Fixed time beats instead of `pumpAndSettle()` - robust against any
//    future ambient animation.
// 2. The card sits inside a SingleChildScrollView; on the 800x600 test
//    surface the CTA is below the fold, so `tester.tap` needs a
//    scrollUntilVisible first or the tap silently lands on nothing.
//
// Run with: flutter test test/sign_up_screen_test.dart

=======
>>>>>>> Stashed changes
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:smart_planet/l10n/generated/app_localizations.dart';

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
<<<<<<< Updated upstream
      child: MaterialApp.router(routerConfig: _testRouter()),
=======
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
>>>>>>> Stashed changes
    ),
  );
  // Fixed beat instead of pumpAndSettle - see the file-top note. The SVG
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
    testWidgets('renders every section of the screen', (tester) async {
      await _pumpSignUp(tester);

      // Hero (v1.7: circle emblem + "Join the green side")
      expect(find.byIcon(Icons.local_florist), findsOneWidget);
      expect(find.text('Join the green side'), findsOneWidget);
      // Card - identity providers first, then the form (design order)
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('OR'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('I agree to the '), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget); // idle CTA label
      // Footer
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('typing drives the password-strength meter', (tester) async {
      await _pumpSignUp(tester);

      // Field order top-to-bottom: 0 = name, 1 = email, 2 = password.
      await tester.enterText(find.byType(TextField).at(2), 'abc');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Weak'), findsOneWidget);

      // Now push it over the Strong threshold (12+ chars, 4 varieties):
      await tester.enterText(find.byType(TextField).at(2), 'Abcdefgh123!@');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Strong'), findsOneWidget);
      expect(find.text('Weak'), findsNothing);
    });

    testWidgets('clearing the name shows the validation error on submit',
        (tester) async {
      await _pumpSignUp(tester);

      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Enter your full name.'), findsOneWidget);
      // The choreography must not start from a failed validation:
      expect(find.text('Growing your account...'), findsNothing);
    });

    testWidgets('valid form runs the 3-phase CTA then lands on /home',
        (tester) async {
      await _pumpSignUp(tester);

      // Seeded persona = valid name+email; only the password is missing.
      await tester.enterText(find.byType(TextField).at(2), 'Planthappy1');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Create Account'));

<<<<<<< Updated upstream
      // Phase 1 - "network" beat (controller waits 1.2 s).
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Growing your account...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Phase 2 - success beat (listener also schedules the 0.9 s hop).
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Welcome, Elena!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Phase 3 - pushReplacement('/home') fired during the 0.9 s window.
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pump(const Duration(milliseconds: 200)); // settle route swap
      expect(find.text('HOME-PROBE'), findsOneWidget);
      expect(find.text('Create Account'), findsNothing); // auth stack replaced
    });
=======
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Growing your account...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1200));
        expect(find.text('Welcome, Elena!'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1000));
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
        );

        expect(find.text('HOME-PROBE'), findsOneWidget);
        expect(find.byType(SignUpScreen), findsNothing);
        expect(find.text('Create Account'), findsNothing);
      },
    );
>>>>>>> Stashed changes
  });
}
