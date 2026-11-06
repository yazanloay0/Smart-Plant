import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/Admin/home_admin.dart';
import '../../features/ar/application/ar_model_registry.dart';
import '../../features/ar/presentation/screens/ar_preview_screen.dart';
import '../../features/ar/presentation/screens/create_3d_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/shell/presentation/screens/home_shell_screen.dart';

abstract final class AppRoutes {
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String admin = '/admin';
  static const String arPreview = '/ar-preview';
  static const String create3d = '/create-3d';
}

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
        builder: (context, state) => const HomeShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        name: 'admin',
        builder: (context, state) => const HomeAdmin(),
      ),
      GoRoute(
        path: AppRoutes.arPreview,
        name: 'ar-preview',
        builder: (context, state) {
          final Map<String, String> query = state.uri.queryParameters;

          return ArPreviewScreen(
            modelAsset: query['model'] ?? ArModelRegistry.defaultModel,
            title: query['title'] ?? 'Plant',
            imageAsset: query['image'],
            source: query['source'] ?? 'asset',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.create3d,
        name: 'create-3d',
        builder: (context, state) => const Create3DScreen(),
      ),
    ],
  );
});
