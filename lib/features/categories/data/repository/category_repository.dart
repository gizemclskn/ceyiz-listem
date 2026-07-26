import 'package:hive/hive.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';

/// Kategori verilerinin Hive üzerinden okunup yazılmasından sorumlu
/// repository.
///
/// Box'ın açılması ve adapter register işlemleri HiveInitializer
/// tarafından uygulama başlangıcında yapılır. Bu sınıf yalnızca
/// CRUD işlemlerinden sorumludur.
class CategoryRepository {
  const CategoryRepository();

  /// Tüm kategorileri, sortOrder'a göre artan sırada döndürür.
  List<CategoryModel> getAll() {
    final box = Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox);
    final categories = box.values.toList();
    categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return categories;
  }

  /// Yeni bir kategori ekler.
  Future<void> add(CategoryModel category) async {
    final box = Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox);
    await box.put(category.id, category);
  }

  /// Mevcut bir kategoriyi günceller.
  Future<void> update(CategoryModel category) async {
    final box = Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox);
    await box.put(category.id, category);
  }

  /// Belirtilen id'ye sahip kategoriyi siler.
  Future<void> delete(String id) async {
    final box = Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox);
    await box.delete(id);
  }
}