import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/theme/app_colors.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';
import 'package:ceyiz_listem/features/products/presentation/widgets/add_product_dialog.dart';
import 'package:ceyiz_listem/features/products/presentation/widgets/product_tile.dart';

/// Durum filtresi seçenekleri.
enum ProductStatusFilter { all, pending, purchased }

extension on ProductStatusFilter {
  String get label => switch (this) {
    ProductStatusFilter.all => 'Tümü',
    ProductStatusFilter.pending => 'Bekliyor',
    ProductStatusFilter.purchased => 'Alındı',
  };
}

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  final _searchController = TextEditingController();

  bool _isSearching = false;
  String _searchQuery = '';
  ProductStatusFilter _statusFilter = ProductStatusFilter.all;

  bool get _isFiltering =>
      _searchQuery.isNotEmpty || _statusFilter != ProductStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleExit() async {
    final dueToCategory = AdCounters.instance.hasCategoryPending;
    final dueToUsage = AdCounters.instance.hasUsagePending;

    if (dueToCategory || dueToUsage) {
      await AdService.tryShowInterstitial(
        dueToCategoryThreshold: dueToCategory,
        dueToUsageThreshold: dueToUsage,
      );
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  void _toggleStatus(ProductModel product) {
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

  Future<void> _confirmDelete(String productId, String productName) async {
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
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryStateNotifierProvider);
    final category = categories
        .where((c) => c.id == widget.categoryId)
        .firstOrNull;
    final title = category?.name ?? 'Ürünler';
    final colors = context.colors;

    final allProducts = ref.watch(productStateNotifierProvider);
    final categoryProducts =
        allProducts
            .where((product) => product.categoryId == widget.categoryId)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final query = _searchQuery.trim().toLowerCase();
    final products = categoryProducts.where((product) {
      final matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      final matchesStatus = switch (_statusFilter) {
        ProductStatusFilter.all => true,
        ProductStatusFilter.pending => !product.isPurchased,
        ProductStatusFilter.purchased => product.isPurchased,
      };
      return matchesQuery && matchesStatus;
    }).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleExit();
        if (context.mounted) {
          Navigator.of(context).pop(result);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Ürün ara...',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                )
              : Text(title),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: _toggleSearch,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  for (final filter in ProductStatusFilter.values) ...[
                    ChoiceChip(
                      label: Text(filter.label),
                      selected: _statusFilter == filter,
                      onSelected: (_) => setState(() => _statusFilter = filter),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Text(
                          _isFiltering
                              ? 'Aramanla eşleşen ürün bulunamadı.'
                              : 'Bu koleksiyonda henüz ürün yok.',
                        ),
                      )
                    : _isFiltering
                    ? ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductTile(
                            key: ValueKey(product.id),
                            index: index,
                            product: product,
                            showDragHandle: false,
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => AddProductDialog(
                                  categoryId: widget.categoryId,
                                  product: product,
                                ),
                              );
                            },
                            onToggleStatus: () => _toggleStatus(product),
                            onDelete: () =>
                                _confirmDelete(product.id, product.name),
                          );
                        },
                      )
                    : ReorderableListView.builder(
                        itemCount: products.length,
                        buildDefaultDragHandles: false,
                        onReorderItem: (index, newIndex) {
                          ref
                              .read(productStateNotifierProvider.notifier)
                              .reorder(widget.categoryId, index, newIndex);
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
                                  categoryId: widget.categoryId,
                                  product: product,
                                ),
                              );
                            },
                            onToggleStatus: () => _toggleStatus(product),
                            onDelete: () =>
                                _confirmDelete(product.id, product.name),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Divider(color: colors.borderStrong)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          AddProductDialog(categoryId: widget.categoryId),
                    );
                  },
                  icon: Icon(Icons.add, color: colors.terracotta, size: 20),
                  label: const Text('Ürün ekle'),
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
      ),
    );
  }
}
