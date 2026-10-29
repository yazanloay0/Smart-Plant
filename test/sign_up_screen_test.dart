// Widget tests for the sign-up screen (`smart_planet_sign_up`, v1.7 -
// backfilled in v1.8 so the release notes' coverage is real).
//
// Same two conventions as sign_in_screen_test.dart:
//
// 1. Fixed time beats instead of pumpAndSettle() - robust against any
//    future ambient animation.
// 2. The card sits inside a SingleChildScrollView; on the 800x600 test
//    surface the CTA is below the fold, so tester.tap needs a
//    scrollUntilVisible first or the tap silently lands on nothing.
//
// Run with: flutter test test/sign_up_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_up_screen.dart';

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
  final router = _testRouter();

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(routerConfig: router),
    ),
  );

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

      expect(find.byIcon(Icons.local_florist), findsOneWidget);
      expect(find.text('Join the green side'), findsOneWidget);

      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('OR'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().contains('I agree to the') &&
              widget.text.toPlainText().contains('Terms of Service') &&
              widget.text.toPlainText().contains('Privacy Policy'),
        ),
        findsOneWidget,
      );

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('typing drives the password-strength meter', (tester) async {
      await _pumpSignUp(tester);

      await tester.enterText(find.byType(TextField).at(2), 'abc');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Weak'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).at(2),
        'Abcdefgh123!@',
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Strong'), findsOneWidget);
      expect(find.text('Weak'), findsNothing);
    });

    testWidgets(
      'clearing the name shows the validation error on submit',
      (tester) async {
        await _pumpSignUp(tester);

        await tester.enterText(find.byType(TextField).first, '');
        await tester.pump(const Duration(milliseconds: 100));

        await _scrollToCta(tester);
        await tester.tap(find.text('Create Account'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Enter your full name.'), findsOneWidget);
        expect(find.text('Growing your account...'), findsNothing);
      },
    );

    testWidgets(
      'valid form runs the 3-phase CTA then lands on /home',
      (tester) async {
        await _pumpSignUp(tester);

        await tester.enterText(
          find.byType(TextField).at(2),
          'Planthappy1',
        );
        await tester.pump(const Duration(milliseconds: 100));

        await _scrollToCta(tester);
        await tester.tap(find.text('Create Account'));

        // Phase 1: submitting.
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Growing your account...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Phase 2: success.
        await tester.pump(const Duration(milliseconds: 1200));
        expect(find.text('Welcome, Elena!'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        // Phase 3: wait for navigation and finish route animations.
        await tester.pump(const Duration(milliseconds: 1000));
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
        );

        expect(find.text('HOME-PROBE'), findsOneWidget);
        expect(find.byType(SignUpScreen), findsNothing);
        expect(find.text('Create Account'), findsNothing);
      },
    );
  });
}
