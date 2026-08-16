import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/budget/presentation/providers/total_budget_provider.dart';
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
  CategoryStateNotifier(this._repository, this._ref) : super(const []) {
    load();
  }

  final CategoryRepository _repository;
  final Ref _ref;

  /// Repository'den tüm kategorileri alır ve state'i günceller.
  void load() {
    state = _repository.getAll();
  }

  /// Yeni bir kategori ekler, state'i tazeler ve toplam bütçeyi
  /// gerekiyorsa senkronize eder.
  Future<void> add(CategoryModel category) async {
    await _repository.add(category);
    load();
    await _syncTotalBudgetIfNeeded();
  }

  /// Mevcut bir kategoriyi günceller, state'i tazeler ve toplam bütçeyi
  /// gerekiyorsa senkronize eder.
  Future<void> update(CategoryModel category) async {
    await _repository.update(category);
    load();
    await _syncTotalBudgetIfNeeded();
  }

  /// Belirtilen id'ye sahip kategoriyi siler ve state'i tazeler.
  ///
  /// Silme yalnızca koleksiyon bütçeleri toplamını azaltabileceğinden
  /// (toplam bütçeyi aşma riski yoktur), toplam bütçe senkronizasyonu
  /// tetiklenmez.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    load();
  }

  /// Kategorileri [orderedIds] sırasına göre yeniden sıralar ve her
  /// birinin [CategoryModel.sortOrder] alanını kalıcı olarak günceller.
  ///
  /// Yalnızca sırası gerçekten değişen kategoriler için repository'ye
  /// yazma yapılır; gereksiz Hive işlemlerinden kaçınmak içindir.
  /// Sürükle-bırak ile yeniden sıralama sonrası BudgetScreen tarafından
  /// çağrılır (bkz. `_handleCategoryReorder`).
  Future<void> reorder(List<String> orderedIds) async {
    final byId = {for (final category in state) category.id: category};

    for (var index = 0; index < orderedIds.length; index++) {
      final category = byId[orderedIds[index]];
      if (category == null || category.sortOrder == index) continue;
      await _repository.update(category.copyWith(sortOrder: index));
    }

    load();
  }

  /// Tüm kategorilerin bütçe hedefleri toplamı, kullanıcının girdiği
  /// toplam bütçeyi aşıyorsa toplam bütçeyi bu değere yükseltir ve
  /// UI'ın kullanıcıya bildirim gösterebilmesi için bir olay tetikler.
  Future<void> _syncTotalBudgetIfNeeded() async {
    final categoryBudgetSum = state.fold<int>(
      0,
      (total, category) => total + (category.budgetTarget ?? 0),
    );

    final adjusted = await _ref
        .read(totalBudgetProvider.notifier)
        .syncWithCategoryBudgetSum(categoryBudgetSum);

    if (adjusted) {
      _ref.read(budgetAutoAdjustedEventProvider.notifier).state++;
    }
  }
}

/// [CategoryStateNotifier] için provider.
final categoryStateNotifierProvider =
    StateNotifierProvider<CategoryStateNotifier, List<CategoryModel>>((ref) {
      final repository = ref.watch(categoryRepositoryProvider);
      return CategoryStateNotifier(repository, ref);
    });
