import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';
import 'package:ceyiz_listem/features/products/presentation/widgets/product_tile.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryStateNotifierProvider);
    final category = categories.where((c) => c.id == categoryId).firstOrNull;
    final title = category?.name ?? 'Ürünler';

    final allProducts = ref.watch(productStateNotifierProvider);
    final products =
        allProducts
            .where((product) => product.categoryId == categoryId)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: products.isEmpty
          ? const Center(child: Text('Bu koleksiyonda henüz ürün yok.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductTile(product: products[index]);
              },
            ),
    );
  }
}
