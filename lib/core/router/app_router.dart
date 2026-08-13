import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/features/budget/presentation/screens/budget_screen.dart';
import 'package:ceyiz_listem/features/categories/presentation/screens/category_screen.dart';
import 'package:ceyiz_listem/features/home/presentation/screens/home_page.dart';
import 'package:ceyiz_listem/features/products/presentation/screens/product_screen.dart';
import 'package:ceyiz_listem/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:ceyiz_listem/features/settings/presentation/screens/settings_screen.dart';
import 'package:ceyiz_listem/features/splash/presentation/screens/splash_screen.dart';
import 'package:ceyiz_listem/shared/widgets/app_shell.dart';

class AppRouter {
  const AppRouter._();

  // Her branch kendi Navigator'ını tutar, böylece sekmeler arası geçişte
  // her sekmenin kendi push/pop yığını (state) korunur (bkz. Task 17).
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _homeNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'home');
  static final GlobalKey<NavigatorState> _categoriesNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'categories');
  static final GlobalKey<NavigatorState> _budgetNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'budget');
  static final GlobalKey<NavigatorState> _settingsNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'settings');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // Açılış ekranı — StatefulShellRoute dışında, tam ekran ve
      // alt navigasyon barı olmadan gösterilir.
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          // Branch 0 — Ana sayfa
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomePage()),
            ],
          ),
          // Branch 1 — Koleksiyon (kategori + ürün ekranları aynı branch'te,
          // böylece ürün ekranından geri tuşu kategori listesine döner ve
          // sekme değişiminde ürün ekranı state'i korunur).
          StatefulShellBranch(
            navigatorKey: _categoriesNavigatorKey,
            routes: [
              GoRoute(
                path: '/categories',
                builder: (context, state) => const CategoryScreen(),
                routes: [
                  GoRoute(
                    path: ':categoryId/products',
                    builder: (context, state) {
                      final categoryId = state.pathParameters['categoryId']!;
                      return ProductScreen(categoryId: categoryId);
                    },
                  ),
                ],
              ),
            ],
          ),
          // Branch 2 — Bütçe
          StatefulShellBranch(
            navigatorKey: _budgetNavigatorKey,
            routes: [
              GoRoute(
                path: '/budget',
                builder: (context, state) => const BudgetScreen(),
              ),
            ],
          ),
          // Branch 3 — Ayarlar (Sprint 7).
          StatefulShellBranch(
            navigatorKey: _settingsNavigatorKey,
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) => const PrivacyPolicyScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
