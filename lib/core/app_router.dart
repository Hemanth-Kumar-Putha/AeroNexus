import 'package:go_router/go_router.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/placeholders/placeholders.dart';

/// Every screen of the app lives here. Later we add auth guards with
/// `redirect:` so /ops is only reachable by employees.
final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/book', builder: (_, __) => const PassengerPortalPage()),
    GoRoute(path: '/ops', builder: (_, __) => const OpsDashboardPage()),
  ],
);
