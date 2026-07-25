import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_repository_provider.dart';

/// Kategori listesinin state yönetiminden sorumlu [StateNotifier].
///
/// Veri erişimi [CategoryRepository] üzerinden yapılır; bu sınıf
/// yalnızca repository çağrılarını yönetir ve state'i günceller.
///
/// Oluşturulduğu anda mevcut kategorileri otomatik olarak yükler;
/// UI katmanının manuel olarak load() çağırması gerekmez.
class CategoryStateNotifier extends StateNotifier<List<CategoryModel>> {
  CategoryStateNotifier(this._repository) : super(const []) {
    load();
  }

  final CategoryRepository _repository;

  /// Repository'den tüm kategorileri alır ve state'i günceller.
  void load() {
    state = _repository.getAll();
  }

  /// Yeni bir kategori ekler ve state'i tazeler.
  Future<void> add(CategoryModel category) async {
    await _repository.add(category);
    load();
  }

  /// Mevcut bir kategoriyi günceller ve state'i tazeler.
  Future<void> update(CategoryModel category) async {
    await _repository.update(category);
    load();
  }

  /// Belirtilen id'ye sahip kategoriyi siler ve state'i tazeler.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    load();
  }
}

/// [CategoryStateNotifier] için provider.
final categoryStateNotifierProvider =
    StateNotifierProvider<CategoryStateNotifier, List<CategoryModel>>((ref) {
      final repository = ref.watch(categoryRepositoryProvider);
      return CategoryStateNotifier(repository);
    });