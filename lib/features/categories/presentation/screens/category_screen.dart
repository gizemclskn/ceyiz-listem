import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/add_category_dialog.dart';
import 'package:ceyiz_listem/features/categories/presentation/widgets/category_tile.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_repository_provider.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  /// Bir koleksiyona giriş anında (tıklama anında) çağrılır.
  ///
  /// Sayaç burada, ekran gerçekten oluşturulmadan önce artırılır —
  /// böylece aynı koleksiyona sekme değişimiyle (Navigator pop'u
  /// olmadan) tekrar tekrar girilse bile her tıklama sayılır. Eşiğe
  /// ulaşılmışsa, koleksiyona girmeden hemen önce interstitial denenir.
  Future<void> _enterCollection(BuildContext context, String categoryId) async {
    AdCounters.instance.recordCategoryEntry();

    final dueToCategory = AdCounters.instance.hasCategoryPending;
    final dueToUsage = AdCounters.instance.hasUsagePending;
    if (dueToCategory || dueToUsage) {
      await AdService.tryShowInterstitial(
        dueToCategoryThreshold: dueToCategory,
        dueToUsageThreshold: dueToUsage,
      );
    }

    if (context.mounted) {
      context.go('/categories/$categoryId/products');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String categoryId,
    String categoryName,
  ) async {
    final productCount = ref
        .read(productRepositoryProvider)
        .getByCategoryId(categoryId)
        .length;

    final message = productCount > 0
        ? '"$categoryName" kategorisini ve içindeki $productCount ürünü silmek istediğine emin misin?'
        : '"$categoryName" kategorisini silmek istediğine emin misin?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.colors;
        return AlertDialog(
          backgroundColor: colors.cream,
          title: const Text('Kategoriyi sil'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('Sil', style: TextStyle(color: colors.dangerText)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref
          .read(productStateNotifierProvider.notifier)
          .deleteByCategoryId(categoryId);
      ref.read(categoryStateNotifierProvider.notifier).delete(categoryId);
    }
  }

  void _openAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddCategoryDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryStateNotifierProvider);
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: categories.isEmpty
                  ? const Center(child: Text('Henüz kategori eklenmedi.'))
                  : ListView.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return CategoryTile(
                          category: category,
                          onTap: () => _enterCollection(context, category.id),
                          onEdit: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) =>
                                  AddCategoryDialog(category: category),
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
            ),
            const SizedBox(height: 12),
            Row(
              children: [Expanded(child: Divider(color: colors.borderStrong))],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openAddDialog(context),
                icon: Icon(Icons.add, color: colors.terracotta, size: 20),
                label: const Text('Koleksiyon ekle'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.terracotta,
                  side: BorderSide(color: colors.terracotta, width: 1.2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
