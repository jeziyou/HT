import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/child/home/child_home_page.dart';
import '../../presentation/child/training/training_page.dart';
import '../../presentation/parent/auth/auth_page.dart';
import '../../presentation/parent/dashboard/dashboard_page.dart';
import '../../presentation/parent/plan/plan_page.dart';
import '../../presentation/parent/settings/settings_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ChildHomePage(),
      ),
      GoRoute(
        path: '/child/home',
        builder: (context, state) => const ChildHomePage(),
      ),
      GoRoute(
        path: '/child/training',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return TrainingPage(
            module: extra?['module'] ?? 'language',
            subModule: extra?['subModule'] ?? 'vocabulary',
            difficulty: extra?['difficulty'] ?? 1,
          );
        },
      ),
      GoRoute(
        path: '/parent/auth',
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: '/parent/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/parent/plan',
        builder: (context, state) => const PlanPage(),
      ),
      GoRoute(
        path: '/parent/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});