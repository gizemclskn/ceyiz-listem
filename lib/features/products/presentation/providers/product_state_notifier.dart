import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_repository_provider.dart';

/// Ürün listesinin state yönetiminden sorumlu [StateNotifier].
///
/// Tüm ürünleri tutar; kategoriye özel filtreleme UI katmanında
/// yapılır. Oluşturulduğu anda mevcut ürünleri otomatik olarak yükler.
class ProductStateNotifier extends StateNotifier<List<ProductModel>> {
  ProductStateNotifier(this._repository) : super(const []) {
    load();
  }

  final ProductRepository _repository;

  /// Repository'den tüm ürünleri alır ve state'i günceller.
  void load() {
    state = _repository.getAll();
  }

  /// Yeni bir ürün ekler ve state'i tazeler.
  Future<void> add(ProductModel product) async {
    await _repository.add(product);
    load();
  }

  /// Mevcut bir ürünü günceller ve state'i tazeler.
  Future<void> update(ProductModel product) async {
    await _repository.update(product);
    load();
  }

  /// Belirtilen id'ye sahip ürünü siler ve state'i tazeler.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    load();
  }

  /// Belirtilen kategoriye ait tüm ürünleri siler ve state'i tazeler.
  ///
  /// Kategori silme akışında (cascade delete) kullanılır.
  Future<void> deleteByCategoryId(String categoryId) async {
    await _repository.deleteByCategoryId(categoryId);
    load();
  }

  /// Belirli bir kategori içindeki ürünlerin sırasını değiştirir.
  ///
  /// [oldIndex] ve [newIndex], yalnızca o kategorinin ürün listesi
  /// içindeki konumları ifade eder (tüm ürün listesi değil).
  Future<void> reorder(String categoryId, int oldIndex, int newIndex) async {
    final categoryProducts =
        state.where((product) => product.categoryId == categoryId).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    var targetIndex = newIndex;
    if (targetIndex > oldIndex) {
      targetIndex -= 1;
    }

    final movedProduct = categoryProducts.removeAt(oldIndex);
    categoryProducts.insert(targetIndex, movedProduct);

    for (var i = 0; i < categoryProducts.length; i++) {
      final product = categoryProducts[i];
      if (product.sortOrder != i) {
        final updatedProduct = ProductModel(
          id: product.id,
          name: product.name,
          categoryId: product.categoryId,
          iconCodePoint: product.iconCodePoint,
          price: product.price,
          note: product.note,
          isPurchased: product.isPurchased,
          sortOrder: i,
          createdAt: product.createdAt,
        );
        await _repository.update(updatedProduct);
      }
    }

    load();
  }

  /// Belirtilen kategoriye ait ürünleri, sortOrder'a göre sıralı döndürür.
  List<ProductModel> productsForCategory(String categoryId) {
    final filtered = state
        .where((product) => product.categoryId == categoryId)
        .toList();
    filtered.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return filtered;
  }
}

/// [ProductStateNotifier] için provider.
final productStateNotifierProvider =
    StateNotifierProvider<ProductStateNotifier, List<ProductModel>>((ref) {
      final repository = ref.watch(productRepositoryProvider);
      return ProductStateNotifier(repository);
    });
