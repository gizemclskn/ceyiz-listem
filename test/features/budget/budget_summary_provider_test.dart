import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ceyiz_listem/features/budget/presentation/providers/budget_summary_provider.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';

///import 'package:ceyiz_listem/features/categories/presentation/providers/category_repository_provider.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';

///import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_repository_provider.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_repository_provider.dart';

import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';

/// Test amaçlı sabit state döndüren sahte notifier'lar.
///
/// Gerçek notifier'lar Hive/Repository'ye bağlı olduğu için testte
/// kullanılmazlar; yalnızca state'i doğrudan set ederler.
class FakeCategoryRepository extends CategoryRepository {
  FakeCategoryRepository(this.categories);

  final List<CategoryModel> categories;

  @override
  List<CategoryModel> getAll() => categories;

  @override
  Future<void> add(CategoryModel category) async {}

  @override
  Future<void> update(CategoryModel category) async {}

  @override
  Future<void> delete(String id) async {}
}

class FakeProductRepository extends ProductRepository {
  FakeProductRepository(this.products);

  final List<ProductModel> products;

  @override
  List<ProductModel> getAll() => products;

  @override
  List<ProductModel> getByCategoryId(String categoryId) =>
      products.where((e) => e.categoryId == categoryId).toList();

  @override
  Future<void> add(ProductModel product) async {}

  @override
  Future<void> update(ProductModel product) async {}

  @override
  Future<void> delete(String id) async {}

  @override
  Future<void> deleteByCategoryId(String categoryId) async {}
}

CategoryModel _category({
  required String id,
  String name = 'Test Kategori',
  int? budgetTarget,
  int sortOrder = 0,
}) {
  return CategoryModel(
    id: id,
    name: name,
    iconCodePoint: 0xe000,
    colorValue: 0xFFFFFFFF,
    sortOrder: sortOrder,
    createdAt: DateTime(2026),
    budgetTarget: budgetTarget,
  );
}

ProductModel _product({
  required String id,
  required String categoryId,
  required int price,
  bool isPurchased = false,
  int sortOrder = 0,
}) {
  return ProductModel(
    id: id,
    name: 'Test Ürün',
    categoryId: categoryId,
    iconCodePoint: 0xe000,
    price: price,
    note: null,
    isPurchased: isPurchased,
    sortOrder: sortOrder,
    createdAt: DateTime(2026),
  );
}

ProviderContainer _makeContainer({
  required List<CategoryModel> categories,
  required List<ProductModel> products,
}) {
  final container = ProviderContainer(
    overrides: [
      categoryRepositoryProvider.overrideWith(
        (ref) => FakeCategoryRepository(categories),
      ),
      productRepositoryProvider.overrideWith(
        (ref) => FakeProductRepository(products),
      ),
    ],
  );

  addTearDown(container.dispose);
  return container;
}

void main() {
  group('budgetSummaryProvider', () {
    test('kategori yoksa BudgetSummary.empty döner', () {
      final container = _makeContainer(
        categories: const [],
        products: const [],
      );

      final summary = container.read(budgetSummaryProvider);

      expect(summary.totalTarget, isNull);
      expect(summary.totalSpent, 0);
      expect(summary.totalEstimated, 0);
      expect(summary.breakdown, isEmpty);
    });

    test('hiçbir kategoride budgetTarget girilmemişse totalTarget null, '
        'ama spent/estimated tüm ürünleri kapsar', () {
      final categories = [
        _category(id: 'c1', budgetTarget: null),
        _category(id: 'c2', budgetTarget: null),
      ];
      final products = [
        _product(id: 'p1', categoryId: 'c1', price: 1000, isPurchased: true),
        _product(id: 'p2', categoryId: 'c2', price: 500, isPurchased: false),
      ];

      final container = _makeContainer(
        categories: categories,
        products: products,
      );
      final summary = container.read(budgetSummaryProvider);

      expect(summary.totalTarget, isNull);
      expect(summary.totalSpent, 1000);
      expect(summary.totalEstimated, 1500);
      expect(summary.breakdown, isEmpty);
    });

    test('breakdown yalnızca budgetTarget girilmiş kategorileri içerir', () {
      final categories = [
        _category(id: 'c1', name: 'Hedefli', budgetTarget: 5000),
        _category(id: 'c2', name: 'Hedefsiz', budgetTarget: null),
      ];
      final products = [
        _product(id: 'p1', categoryId: 'c1', price: 2000, isPurchased: true),
        _product(id: 'p2', categoryId: 'c1', price: 1000, isPurchased: false),
        _product(id: 'p3', categoryId: 'c2', price: 300, isPurchased: true),
      ];

      final container = _makeContainer(
        categories: categories,
        products: products,
      );
      final summary = container.read(budgetSummaryProvider);

      // totalTarget yalnızca hedefli kategorinin hedefini içerir.
      expect(summary.totalTarget, 5000);

      // spent/estimated her iki kategoriyi de kapsar.
      expect(summary.totalSpent, 2300);
      expect(summary.totalEstimated, 3300);

      // breakdown yalnızca hedefli kategoriyi içerir.
      expect(summary.breakdown, hasLength(1));
      final entry = summary.breakdown.single;
      expect(entry.categoryId, 'c1');
      expect(entry.budgetTarget, 5000);
      expect(entry.spent, 2000);
      expect(entry.estimated, 3000);
    });

    test('birden fazla hedefli kategoride totalTarget toplanır', () {
      final categories = [
        _category(id: 'c1', budgetTarget: 3000),
        _category(id: 'c2', budgetTarget: 7000),
        _category(id: 'c3', budgetTarget: null),
      ];

      final container = _makeContainer(
        categories: categories,
        products: const [],
      );
      final summary = container.read(budgetSummaryProvider);

      expect(summary.totalTarget, 10000);
      expect(summary.breakdown, hasLength(2));
    });

    test('kategorinin ürünü yoksa spent ve estimated 0 olur', () {
      final categories = [_category(id: 'c1', budgetTarget: 1000)];

      final container = _makeContainer(
        categories: categories,
        products: const [],
      );
      final summary = container.read(budgetSummaryProvider);

      final entry = summary.breakdown.single;
      expect(entry.spent, 0);
      expect(entry.estimated, 0);
      expect(entry.progress, 0);
      expect(entry.isOverBudget, isFalse);
    });

    test('progress ve isOverBudget doğru hesaplanır', () {
      final categories = [_category(id: 'c1', budgetTarget: 1000)];
      final products = [
        _product(id: 'p1', categoryId: 'c1', price: 1200, isPurchased: true),
      ];

      final container = _makeContainer(
        categories: categories,
        products: products,
      );
      final summary = container.read(budgetSummaryProvider);

      final entry = summary.breakdown.single;
      expect(entry.spent, 1200);
      expect(entry.progress, 1.2);
      expect(entry.isOverBudget, isTrue);
    });

    test('isPurchased == false olan ürünler spent\'e dahil edilmez, '
        'ama estimated\'e dahil edilir', () {
      final categories = [_category(id: 'c1', budgetTarget: 5000)];
      final products = [
        _product(id: 'p1', categoryId: 'c1', price: 1000, isPurchased: false),
        _product(id: 'p2', categoryId: 'c1', price: 2000, isPurchased: false),
      ];

      final container = _makeContainer(
        categories: categories,
        products: products,
      );
      final summary = container.read(budgetSummaryProvider);

      final entry = summary.breakdown.single;
      expect(entry.spent, 0);
      expect(entry.estimated, 3000);
    });

    test('başka kategoriye ait ürünler karışmaz (categoryId filtrelemesi)', () {
      final categories = [
        _category(id: 'c1', budgetTarget: 1000),
        _category(id: 'c2', budgetTarget: 2000),
      ];
      final products = [
        _product(id: 'p1', categoryId: 'c1', price: 100, isPurchased: true),
        _product(id: 'p2', categoryId: 'c2', price: 200, isPurchased: true),
      ];

      final container = _makeContainer(
        categories: categories,
        products: products,
      );
      final summary = container.read(budgetSummaryProvider);

      final c1 = summary.breakdown.firstWhere((e) => e.categoryId == 'c1');
      final c2 = summary.breakdown.firstWhere((e) => e.categoryId == 'c2');

      expect(c1.spent, 100);
      expect(c2.spent, 200);
    });
  });
}
