import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/features/categories/presentation/screens/category_screen.dart';
import 'package:ceyiz_listem/features/home/presentation/screens/home_page.dart';

class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoryScreen(),
      ),
      GoRoute(
        path: '/categories/:categoryId/products',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId']!;
          return Scaffold(
            appBar: AppBar(title: const Text('Ürünler')),
            body: Center(child: Text('categoryId: $categoryId')),
          );
        },
      ),
    ],
  );
}
