import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_planet/core/router/app_router.dart';
import 'package:smart_planet/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:smart_planet/l10n/generated/app_localizations.dart';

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
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('ADMIN-PROBE'))),
      ),
    ],
  );
}

Future<void> _pumpSignIn(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        routerConfig: _testRouter(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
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
    testWidgets('renders every section of the screen', (tester) async {
      await _pumpSignIn(tester);

      expect(find.byIcon(Icons.local_florist), findsOneWidget);
      expect(find.text("Let's Get Started!"), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Remember me'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('OR SIGN IN WITH'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text("Don't have an account?"), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
    });

    testWidgets('clearing the email shows the validation error on submit',
        (tester) async {
      await _pumpSignIn(tester);

      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Please enter a valid email address.'),
        findsOneWidget,
      );
      expect(find.text('Connecting to Greenhouse...'), findsNothing);
    });

    testWidgets('eye toggle flips password obfuscation', (tester) async {
      await _pumpSignIn(tester);

      TextField passwordField() =>
          tester.widget<TextField>(find.byType(TextField).at(1));
      expect(passwordField().obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump(const Duration(milliseconds: 100));

      expect(passwordField().obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('valid credentials run the 3-phase CTA then land on /home',
        (tester) async {
      await _pumpSignIn(tester);

      await _scrollToCta(tester);
      await tester.tap(find.text('Sign In'));

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Connecting to Greenhouse...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Welcome, Elena!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.text('HOME-PROBE'), findsOneWidget);
      expect(find.text('Sign In'), findsNothing); // auth stack was replaced
    });

    testWidgets('admin credentials land on /admin', (tester) async {
      await _pumpSignIn(tester);

      await tester.enterText(
        find.byType(TextField).first,
        'admin@smartplant.com',
      );
      await tester.enterText(find.byType(TextField).at(1), 'Admin@123');
      await tester.pump(const Duration(milliseconds: 100));

      await _scrollToCta(tester);
      await tester.tap(find.text('Sign In'));

      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.text('ADMIN-PROBE'), findsOneWidget);
      expect(find.text('HOME-PROBE'), findsNothing);
    });
  });
}
