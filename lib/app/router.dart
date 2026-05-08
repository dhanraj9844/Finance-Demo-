import '../features/settings/screens/settings_screen.dart';
import 'package:finance_demo/features/goals/screens/goals_screen.dart';
import 'package:finance_demo/features/insights/screens/insights_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/transactions/screens/add_transaction_screen.dart';
import '../features/transactions/screens/transaction_list_screen.dart';
import '../features/goals/screens/goals_screen.dart';
import '../features/insights/screens/insights_screen.dart';
import '../features/goals/screens/add_goal_screen.dart';
import '../shared/widgets/main_shell.dart';
import '../data/datasources/auth_datasource.dart';

// Route name constants — use these instead of raw strings
class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const addTxn = '/add-transaction';
  static const transactions = '/transactions';
  static const goals = '/goals';
  static const insights = '/insights';
  static const settings = '/settings';
}

// Router provider — Riverpod watches auth state and redirects
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,

    // Redirect logic based on login state
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Not logged in and trying to access app → go to login
      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;

      // Logged in and on auth screen → go to home
      if (isLoggedIn && isAuthRoute) return AppRoutes.home;

      return null; // no redirect needed
    },

    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      // Shell route wraps home/transactions/goals/insights
      // with bottom navigation bar
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.transactions,
            builder: (context, state) => const TransactionListScreen(),
          ),
          GoRoute(
            path: AppRoutes.goals,
            builder: (context, state) => const GoalsScreen(),
          ),
          GoRoute(
            path: AppRoutes.insights,
            builder: (context, state) => const InsightsScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addTxn,
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/add-goal',
        builder: (context, state) => const AddGoalScreen(),
      ),
    ],
  );
});
