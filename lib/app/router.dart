import 'package:go_router/go_router.dart';
import '../features/showcase/presentation/pages/showcase_page.dart';
import '../features/auth/presentation/pages/welcome_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/home/presentation/pages/dashboard_page.dart';
import '../features/craftsmen/presentation/pages/craftsmen_page.dart';
import '../features/craftsmen/presentation/pages/craftsman_profile_page.dart';

/// The central GoRouter routing table configuration.
final GoRouter router = GoRouter(
  initialLocation: '/welcome',
  routes: [
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomePage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) {
        final tabStr = state.uri.queryParameters['tab'];
        final initialTab = int.tryParse(tabStr ?? '0') ?? 0;
        return DashboardPage(initialTab: initialTab);
      },
    ),
    GoRoute(
      path: '/craftsmen/:category',
      builder: (context, state) {
        final category = state.pathParameters['category'] ?? 'سباكة';
        return CraftsmenPage(categoryName: category);
      },
    ),
    GoRoute(
      path: '/craftsman/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return CraftsmanProfilePage(craftsmanId: id);
      },
    ),
    GoRoute(
      path: '/showcase',
      builder: (context, state) => const ShowcasePage(),
    ),
  ],
);

