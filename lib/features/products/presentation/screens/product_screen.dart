import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';
import 'package:ceyiz_listem/features/products/presentation/widgets/add_product_dialog.dart';
import 'package:ceyiz_listem/features/products/presentation/widgets/product_tile.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.categoryId});

  final String categoryId;

  void _toggleStatus(WidgetRef ref, ProductModel product) {
    final updated = ProductModel(
      id: product.id,
      name: product.name,
      categoryId: product.categoryId,
      iconCodePoint: product.iconCodePoint,
      price: product.price,
      note: product.note,
      isPurchased: !product.isPurchased,
      sortOrder: product.sortOrder,
      createdAt: product.createdAt,
    );
    ref.read(productStateNotifierProvider.notifier).update(updated);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String productId,
    String productName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.colors;
        return AlertDialog(
          backgroundColor: colors.cream,
          title: const Text('Ürünü sil'),
          content: Text('"$productName" ürününü silmek istediğine emin misin?'),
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
      ref.read(productStateNotifierProvider.notifier).delete(productId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryStateNotifierProvider);
    final category = categories.where((c) => c.id == categoryId).firstOrNull;
    final title = category?.name ?? 'Ürünler';
    final colors = context.colors;

    final allProducts = ref.watch(productStateNotifierProvider);
    final products =
        allProducts
            .where((product) => product.categoryId == categoryId)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: products.isEmpty
                  ? const Center(child: Text('Bu koleksiyonda henüz ürün yok.'))
                  : ReorderableListView.builder(
                      itemCount: products.length,
                      buildDefaultDragHandles: false,
                      onReorderItem: (index, newIndex) {
                        ref
                            .read(productStateNotifierProvider.notifier)
                            .reorder(categoryId, index, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductTile(
                          key: ValueKey(product.id),
                          index: index,
                          product: product,
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => AddProductDialog(
                                categoryId: categoryId,
                                product: product,
                              ),
                            );
                          },
                          onToggleStatus: () => _toggleStatus(ref, product),
                          onDelete: () => _confirmDelete(
                            context,
                            ref,
                            product.id,
                            product.name,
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
            OutlinedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>
                      AddProductDialog(categoryId: categoryId),
                );
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.terracotta, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: const Text('+ Ürün ekle'),
            ),
          ],
        ),
      ),
    );
  }
}
