import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/add_category_dialog.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/category_tile.dart';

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
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryTile(
                  category: category,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddCategoryDialog(category: category),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddCategoryDialog(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}