import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/add_category_dialog.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/category_tile.dart';

// Not: Bu ekrandaki silme işlemi şu an Product feature'ı ile
// ilişkili değildir. Sprint 3'te Product-Category ilişkisi
// kurulduğunda, silme davranışı (engelleme / kategorisiz bırakma)
// ayrı bir ADR ile netleştirilecektir.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String categoryId,
    String categoryName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('Kategoriyi sil'),
        content: Text('"$categoryName" kategorisini silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
         TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sil',
              style: TextStyle(color: AppColors.dangerText),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(categoryStateNotifierProvider.notifier).delete(categoryId);
    }
  }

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
                  onDelete: () => _confirmDelete(
                    context,
                    ref,
                    category.id,
                    category.name,
                  ),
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