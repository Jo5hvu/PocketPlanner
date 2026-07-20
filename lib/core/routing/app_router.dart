import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/core/widgets/app_shell.dart';
import 'package:pocket_planner/features/budgets/screens/budgets_screen.dart';
import 'package:pocket_planner/features/authentication/screens/forgot_password_screen.dart';
import 'package:pocket_planner/features/authentication/screens/login_screen.dart';
import 'package:pocket_planner/features/authentication/screens/register_screen.dart';
import 'package:pocket_planner/features/authentication/screens/verify_email_screen.dart';
import 'package:pocket_planner/features/dashboard/screens/dashboard_screen.dart';
import 'package:pocket_planner/features/commitments/screens/commitments_screen.dart';
import 'package:pocket_planner/features/categories/screens/manage_categories_screen.dart';
import 'package:pocket_planner/features/security/screens/security_screen.dart';
import 'package:pocket_planner/features/notifications/screens/notification_settings_screen.dart';
import 'package:pocket_planner/features/goals/screens/goals_screen.dart';
import 'package:pocket_planner/features/onboarding/screens/onboarding_screen.dart';
import 'package:pocket_planner/features/profile/screens/profile_screen.dart';
import 'package:pocket_planner/features/accounts/screens/accounts_screen.dart';
import 'package:pocket_planner/features/transactions/screens/add_transaction_screen.dart';
import 'package:pocket_planner/features/transactions/screens/transactions_screen.dart';
import 'package:pocket_planner/features/monthly_plan/screens/monthly_plan_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter({required String initialLocation}) => GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/commitments/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          const CommitmentsScreen(openAddOnStart: true),
    ),
    GoRoute(
      path: '/commitments',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CommitmentsScreen(),
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: '/security',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SecurityScreen(),
    ),
    GoRoute(
      path: '/categories',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ManageCategoriesScreen(),
    ),
    GoRoute(
      path: '/budgets',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BudgetsScreen(),
    ),
    GoRoute(
      path: '/accounts',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AccountsScreen(),
    ),
    GoRoute(
      path: '/monthly-plan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const MonthlyPlanScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) =>
          VerifyEmailScreen(email: state.extra as String? ?? ''),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/transactions',
              builder: (context, state) => const TransactionsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/add',
              builder: (context, state) => const AddTransactionScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/goals',
              builder: (context, state) => const GoalsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
