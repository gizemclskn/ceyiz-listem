import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Tek bir kategorinin bütçe kırılımını temsil eder.
///
/// Yalnızca [budgetTarget] girilmiş kategoriler için üretilir.
class CategoryBudgetBreakdown {
  const CategoryBudgetBreakdown({
    required this.categoryId,
    required this.categoryName,
    required this.iconCodePoint,
    required this.colorValue,
    required this.budgetTarget,
    required this.spent,
    required this.estimated,
  });

  final String categoryId;
  final String categoryName;
  final int iconCodePoint;
  final int colorValue;

  /// Kuruş cinsinden hedef. Bu listeye giren kategorilerde her zaman
  /// null-olmayan bir değerdir.
  final int budgetTarget;

  /// Kuruş cinsinden, yalnızca alınmış ürünlerin toplamı.
  final int spent;

  /// Kuruş cinsinden, alınmış + alınmamış tüm ürünlerin toplamı.
  final int estimated;

  /// Hedefe göre harcama oranı (0.0 - 1.0+ arası, aşım durumunda 1'i geçebilir).
  double get progress => budgetTarget == 0 ? 0 : spent / budgetTarget;

  /// Hedefi aşıp aşmadığı.
  bool get isOverBudget => spent > budgetTarget;
}

/// Tüm koleksiyonun bütçe özeti.
class BudgetSummary {
  const BudgetSummary({
    required this.totalTarget,
    required this.totalSpent,
    required this.totalEstimated,
    required this.breakdown,
  });

  /// Kuruş cinsinden, yalnızca hedefi girilmiş kategorilerin toplamı.
  /// Hiçbir kategoride hedef girilmemişse null.
  final int? totalTarget;

  /// Kuruş cinsinden, tüm kategorilerdeki alınmış ürünlerin toplamı.
  final int totalSpent;

  /// Kuruş cinsinden, tüm kategorilerdeki alınmış + alınmamış ürünlerin
  /// toplamı (koleksiyon tamamlanırsa ulaşılacak tahmini toplam).
  final int totalEstimated;

  /// Yalnızca budgetTarget girilmiş kategorilerin kırılımı.
  final List<CategoryBudgetBreakdown> breakdown;

  static const empty = BudgetSummary(
    totalTarget: null,
    totalSpent: 0,
    totalEstimated: 0,
    breakdown: [],
  );
}

/// [CategoryModel] ve [ProductModel] state'lerinden türetilen, Hive'a
/// yazılmayan salt hesaplama provider'ı.
///
/// Task 10 kararı: hiçbir kategoride budgetTarget girilmemişse
/// [BudgetSummary.totalTarget] null döner; breakdown listesine yalnızca
/// hedefi girilmiş kategoriler girer. totalSpent/totalEstimated ise her
/// zaman TÜM kategorileri kapsar.
final budgetSummaryProvider = Provider<BudgetSummary>((ref) {
  final categories = ref.watch(categoryStateNotifierProvider);
  final products = ref.watch(productStateNotifierProvider);

  if (categories.isEmpty) return BudgetSummary.empty;

  // Ürünleri kategoriId'ye göre gruplayarak O(n) erişim sağlıyoruz;
  // her kategori için ayrı ayrı filtrelemek O(n*m) olurdu.
  final productsByCategory = <String, List<ProductModel>>{};
  for (final product in products) {
    productsByCategory.putIfAbsent(product.categoryId, () => []).add(product);
  }

  int totalSpent = 0;
  int totalEstimated = 0;
  int? totalTarget;
  final breakdown = <CategoryBudgetBreakdown>[];

  for (final category in categories) {
    final categoryProducts = productsByCategory[category.id] ?? const [];

    int categorySpent = 0;
    int categoryEstimated = 0;
    for (final product in categoryProducts) {
      categoryEstimated += product.price;
      if (product.isPurchased) {
        categorySpent += product.price;
      }
    }

    totalSpent += categorySpent;
    totalEstimated += categoryEstimated;

    final budgetTarget = category.budgetTarget;
    if (budgetTarget != null) {
      totalTarget = (totalTarget ?? 0) + budgetTarget;
      breakdown.add(
        CategoryBudgetBreakdown(
          categoryId: category.id,
          categoryName: category.name,
          iconCodePoint: category.iconCodePoint,
          colorValue: category.colorValue,
          budgetTarget: budgetTarget,
          spent: categorySpent,
          estimated: categoryEstimated,
        ),
      );
    }
  }

  return BudgetSummary(
    totalTarget: totalTarget,
    totalSpent: totalSpent,
    totalEstimated: totalEstimated,
    breakdown: breakdown,
  );
});
