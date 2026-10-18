import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';

/// Route paths — plural nouns, no verbs (blueprint REST/routing convention).
abstract final class AppRoutes {
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';
}

/// App-wide navigation graph.
///
/// The welcome onboarding screen is the entry point of the `auth` module.
/// `sign-in`, `sign-up` and `home` are wired as placeholders so the welcome
/// screen's three exits (Get Started / Skip / Sign In) all compile and
/// navigate today — replace the stubs as each module lands.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: 'sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        name: 'sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const _ComingSoonScreen(title: 'Plant Explorer'),
      ),
    ],
  );
});

/// Temporary stand-in for screens that live in other feature modules.
class _ComingSoonScreen extends StatelessWidget {
  const _ComingSoonScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          '$title — coming from its own feature module',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
