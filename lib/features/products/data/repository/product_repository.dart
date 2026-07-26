import 'package:hive/hive.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';

/// Ürün verilerinin Hive üzerinden okunup yazılmasından sorumlu
/// repository.
///
/// Box'ın açılması ve adapter register işlemleri HiveInitializer
/// tarafından uygulama başlangıcında yapılır. Bu sınıf yalnızca
/// CRUD işlemlerinden sorumludur.
class ProductRepository {
  const ProductRepository();

  /// Tüm ürünleri döndürür (kategoriden bağımsız).
  List<ProductModel> getAll() {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    return box.values.toList();
  }

  /// Belirtilen kategoriye ait ürünleri, sortOrder'a göre artan
  /// sırada döndürür.
  List<ProductModel> getByCategoryId(String categoryId) {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    final products = box.values
        .where((product) => product.categoryId == categoryId)
        .toList();
    products.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return products;
  }

  /// Yeni bir ürün ekler.
  Future<void> add(ProductModel product) async {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    await box.put(product.id, product);
  }

  /// Mevcut bir ürünü günceller.
  Future<void> update(ProductModel product) async {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    await box.put(product.id, product);
  }

  /// Belirtilen id'ye sahip ürünü siler.
  Future<void> delete(String id) async {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    await box.delete(id);
  }

  /// Belirtilen kategoriye ait tüm ürünleri siler.
  ///
  /// Kategori silme akışında (cascade delete) kullanılır.
  Future<void> deleteByCategoryId(String categoryId) async {
    final box = Hive.box<ProductModel>(HiveBoxConstants.productsBox);
    final idsToDelete = box.values
        .where((product) => product.categoryId == categoryId)
        .map((product) => product.id)
        .toList();

    for (final id in idsToDelete) {
      await box.delete(id);
    }
  }
}
