import 'package:flutter/widgets.dart'
    show GlobalKey, NavigatorState, ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/Admin/home_admin.dart';
import '../../features/ar/application/ar_model_registry.dart';
import '../../features/ar/presentation/screens/ar_preview_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/delivery/courier_dashboard_screen.dart';
import '../session/session_provider.dart';
import '../../features/experts/chats_screen.dart';
import '../../features/experts/expert_dashboard_screen.dart';
import '../../features/experts/experts_screen.dart';
import '../../features/experts/visit_screens.dart';
import '../../features/seasonal/seasonal_calendar_screen.dart';
import '../../features/my_garden/garden_plant_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/orders/cart_screen.dart';
import '../../features/orders/checkout_screen.dart';
import '../../features/orders/coupon_box.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/profile/addresses_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/favorites_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/shell/presentation/screens/home_shell_screen.dart';
import '../../features/store/presentation/screens/product_details_screen.dart';
import '../../features/vendors/vendor_dashboard_screen.dart';
import '../../features/vendors/vendor_register_screen.dart';
import '../../features/posts/company_page.dart';
import '../../features/experts/expert_page.dart';
import '../../features/shell/presentation/shell_frame.dart';
import '../../features/feedback/feedback.dart';
import '../../features/posts/companies_map.dart';

abstract final class AppRoutes {
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String forgotPassword = '/forgot-password';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String admin = '/admin';
  static const String arPreview = '/ar-preview';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String favorites = '/favorites';
  static const String addresses = '/addresses';
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';
  static const String seasonal = '/seasonal';
  static const String experts = '/experts';
  static const String chats = '/chats';
  static const String expertHome = '/expert';
  static const String courierHome = '/delivery';
  static const String visits = '/visits';
  static const String offers = '/offers';
  static const String vendorHome = '/vendor';
  static const String vendorRegister = '/vendor/register';
  static const String feedback = '/feedback';
  static const String companiesMap = '/companies-map';

  static String product(String id) => '/product/$id';
  static String company(String id) => '/company/$id';
  static String gardenPlant(String id) => '/garden/$id';
  static String expert(String id) => '/experts/$id';
  static String chat(String id) => '/chats/$id';
  static String bookVisit(String expertId) => '/experts/$expertId/book';
}

/// The app's top navigator: for a dialog that must open over whatever page
/// comes next (e.g. right after signing in).
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Each staff area and the one role that may open it.
const Map<String, SessionRole> _staffAreas = {
  AppRoutes.admin: SessionRole.admin,
  AppRoutes.expertHome: SessionRole.expert,
  AppRoutes.courierHome: SessionRole.courier,
  AppRoutes.vendorHome: SessionRole.vendor,
};

/// Customer pages that only make sense with an account.
const List<String> _accountPages = [
  AppRoutes.checkout,
  AppRoutes.orders,
  AppRoutes.addresses,
  AppRoutes.editProfile,
  AppRoutes.notifications,
  AppRoutes.chats,
  AppRoutes.visits,
];

bool _under(String path, String root) =>
    path == root || path.startsWith('$root/');

final appRouterProvider = Provider<GoRouter>((ref) {
  // Signing in or out sends the page through [redirect] again at once.
  final sessionChanged = ValueNotifier<int>(0);
  ref.listen<Session>(sessionProvider, (prev, next) {
    if (prev?.token != next.token) sessionChanged.value++;
  });
  ref.onDispose(sessionChanged.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.welcome,
    refreshListenable: sessionChanged,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final path = state.uri.path;
      // Someone remembered on this device skips the welcome and sign-in
      // pages and lands on their own home (shop, admin panel, ...).
      if (session.signedIn &&
          (path == '/' ||
              path == AppRoutes.welcome ||
              path == AppRoutes.signIn)) {
        return homeRouteFor(session.role);
      }
      // Staff areas: only their own role. After signing out (or with the
      // browser's back button) they can't be opened again.
      for (final MapEntry(key: root, value: role) in _staffAreas.entries) {
        // A company signs up at /vendor/register before it has an account.
        if (path == AppRoutes.vendorRegister) break;
        if (_under(path, root) && session.role != role) {
          return session.signedIn
              ? homeRouteFor(session.role)
              : AppRoutes.welcome;
        }
      }
      if (!session.signedIn && _accountPages.any((r) => _under(path, r))) {
        return AppRoutes.signIn;
      }
      return null;
    },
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
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => ForgotPasswordScreen(
          email: state.extra as String?,
        ),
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
        path: AppRoutes.cart,
        builder: (context, state) =>
            const ShellFrame(tab: 1, child: CartScreen()),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) =>
            const ShellFrame(tab: 1, child: CheckoutScreen()),
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: OrdersScreen()),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: FavoritesScreen()),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: AddressesScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: SettingsScreen()),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: EditProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) =>
            const ShellFrame(tab: -1, child: NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.seasonal,
        builder: (context, state) =>
            const ShellFrame(tab: 3, child: SeasonalCalendarScreen()),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: FeedbackScreen()),
      ),
      GoRoute(
        path: AppRoutes.companiesMap,
        builder: (context, state) =>
            const ShellFrame(tab: 0, child: CompaniesMapScreen()),
      ),
      GoRoute(
        path: AppRoutes.experts,
        builder: (context, state) =>
            const ShellFrame(tab: -1, child: ExpertsScreen()),
      ),
      GoRoute(
        path: '/experts/:id/book',
        builder: (context, state) => ShellFrame(
            child: BookVisitScreen(expertId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.offers,
        builder: (context, state) =>
            const ShellFrame(tab: 1, child: OffersScreen()),
      ),
      GoRoute(
        path: AppRoutes.visits,
        builder: (context, state) =>
            const ShellFrame(tab: 4, child: MyVisitsScreen()),
      ),
      GoRoute(
        path: '/experts/:id',
        builder: (context, state) => ShellFrame(
            child: ExpertDetailScreen(expertId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.chats,
        builder: (context, state) =>
            const ShellFrame(tab: -1, child: ChatsScreen()),
      ),
      GoRoute(
        path: '/chats/:id',
        builder: (context, state) => ShellFrame(
            child: ChatScreen(threadId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.courierHome,
        builder: (context, state) => const CourierDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorHome,
        builder: (context, state) => const VendorDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorRegister,
        builder: (context, state) => const VendorRegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.expertHome,
        builder: (context, state) => const ExpertDashboardScreen(),
      ),
      GoRoute(
        path: '/company/:id',
        builder: (context, state) => ShellFrame(
            child: CompanyPage(companyId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) => ShellFrame(
            tab: 1,
            child:
                ProductDetailsScreen(productId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/garden/:id',
        builder: (context, state) => ShellFrame(
            tab: 3,
            child: GardenPlantScreen(plantId: state.pathParameters['id']!)),
      ),
    ],
  );
});
