import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/calculators/domain/calculator_category.dart';
import '../../features/calculators/presentation/screens/calculator_detail_screen.dart';
import '../../features/calculators/presentation/screens/calculators_screen.dart';
import '../../features/calculators/presentation/screens/favourites_screen.dart';
import '../../features/calculators/presentation/screens/feedback_screen.dart';
import '../../features/calculators/presentation/screens/formula_references_screen.dart';
import '../../features/calculators/presentation/screens/history_screen.dart';
import '../../features/calculators/presentation/screens/home_screen.dart';
import '../../features/calculators/presentation/screens/legal_info_screen.dart';
import '../../features/calculators/presentation/screens/main_shell_screen.dart';
import '../../features/calculators/presentation/screens/settings_screen.dart';

/// Application routes for VAIDYA using GoRouter with stateful bottom-tab branches.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calculators',
                builder: (context, state) {
                  final catId = state.uri.queryParameters['category'];
                  CalculatorCategory? initialCategory;
                  if (catId != null) {
                    initialCategory = CalculatorCategory.values
                        .where((c) => c.id == catId)
                        .firstOrNull;
                  }
                  return CalculatorsScreen(initialCategory: initialCategory);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favourites',
                builder: (context, state) => const FavouritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/calculator/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return CalculatorDetailScreen(calculatorId: id);
        },
      ),
      GoRoute(
        path: '/settings/references',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const FormulaReferencesScreen(),
      ),
      GoRoute(
        path: '/settings/feedback',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: '/settings/about',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final section = state.uri.queryParameters['section'] ?? 'about';
          return LegalInfoScreen(initialSection: section);
        },
      ),
    ],
  );
}
