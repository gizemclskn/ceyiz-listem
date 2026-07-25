import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryStateNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategoriler'),
      ),
      body: categories.isEmpty
          ? const Center(
              child: Text('Henüz kategori eklenmedi.'),
            )
          : ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.name),
                );
              },
            ),
    );
  }
}