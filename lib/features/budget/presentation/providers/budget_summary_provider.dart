import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/budget/presentation/providers/total_budget_provider.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Tek bir kategorinin bütçe kırılımını temsil eder.
///
/// Bütçesi olsun olmasın koleksiyondaki tüm kategoriler için üretilir;
/// [budgetTarget] yalnızca kullanıcı o kategoriye bir hedef girmişse
/// null değildir (bkz. BudgetScreen'de noktasal ilerleme çubuğu, yalnızca
/// [budgetTarget] null değilken gösterilir).
class CategoryBudgetBreakdown {
  const CategoryBudgetBreakdown({
    required this.categoryId,
    required this.categoryName,
    required this.iconCodePoint,
    required this.colorValue,
    required this.budgetTarget,
    required this.spent,
  });

  final String categoryId;
  final String categoryName;
  final int iconCodePoint;
  final int colorValue;

  /// Kuruş cinsinden hedef. Kullanıcı bu kategoriye bütçe girmemişse null.
  final int? budgetTarget;

  /// Kuruş cinsinden, yalnızca alınmış ürünlerin toplamı.
  final int spent;

  /// Hedefe göre harcama oranı (0.0 - 1.0+ arası, aşım durumunda 1'i
  /// geçebilir). Hedef girilmemişse null.
  double? get progress {
    final target = budgetTarget;
    if (target == null) return null;
    return target == 0 ? 0 : spent / target;
  }

  /// Hedefi aşıp aşmadığı. Hedef girilmemişse her zaman false.
  bool get isOverBudget => budgetTarget != null && spent > budgetTarget!;
}

/// Tüm koleksiyonun bütçe özeti.
class BudgetSummary {
  const BudgetSummary({
    required this.totalTarget,
    required this.totalSpent,
    required this.breakdown,
  });

  /// Kuruş cinsinden, kullanıcının [totalBudgetProvider] üzerinden elle
  /// girdiği toplam bütçe. Kullanıcı hiç girmemişse null.
  final int? totalTarget;

  /// Kuruş cinsinden, tüm kategorilerdeki alınmış ürünlerin toplamı.
  final int totalSpent;

  /// Yalnızca budgetTarget girilmiş kategorilerin kırılımı.
  final List<CategoryBudgetBreakdown> breakdown;

  /// Kuruş cinsinden, toplam bütçeden harcananın düşülmesiyle kalan tutar.
  /// Negatifse bütçe aşılmış demektir. Toplam bütçe girilmemişse null.
  int? get remaining => totalTarget == null ? null : totalTarget! - totalSpent;

  static const empty = BudgetSummary(
    totalTarget: null,
    totalSpent: 0,
    breakdown: [],
  );
}

/// [CategoryModel], [ProductModel] ve kullanıcının elle girdiği toplam
/// bütçe state'inden ([totalBudgetProvider]) türetilen, Hive'a
/// yazılmayan salt hesaplama provider'ı.
///
/// Not: totalTarget artık kategori hedeflerinin toplamından hesaplanmıyor;
/// doğrudan kullanıcının girdiği toplam bütçeden geliyor. "Tahmini"
/// (alınmamış ürünler dahil toplam) hesaplaması tamamen kaldırıldı.
/// [BudgetSummary.breakdown] artık bütçesi olsun olmasın tüm kategorileri
/// içerir; her kategorinin harcaması gösterilir, yalnızca bütçe hedefi
/// girilmiş olanlarda ayrıca ilerleme oranı hesaplanabilir.
final budgetSummaryProvider = Provider<BudgetSummary>((ref) {
  final categories = ref.watch(categoryStateNotifierProvider);
  final products = ref.watch(productStateNotifierProvider);
  final totalTarget = ref.watch(totalBudgetProvider);

  if (categories.isEmpty) {
    return BudgetSummary(
      totalTarget: totalTarget,
      totalSpent: 0,
      breakdown: const [],
    );
  }

  // Ürünleri kategoriId'ye göre gruplayarak O(n) erişim sağlıyoruz;
  // her kategori için ayrı ayrı filtrelemek O(n*m) olurdu.
  final productsByCategory = <String, List<ProductModel>>{};
  for (final product in products) {
    productsByCategory.putIfAbsent(product.categoryId, () => []).add(product);
  }

  int totalSpent = 0;
  final breakdown = <CategoryBudgetBreakdown>[];

  for (final category in categories) {
    final categoryProducts = productsByCategory[category.id] ?? const [];

    int categorySpent = 0;
    for (final product in categoryProducts) {
      if (product.isPurchased) {
        categorySpent += product.price;
      }
    }

    totalSpent += categorySpent;

    breakdown.add(
      CategoryBudgetBreakdown(
        categoryId: category.id,
        categoryName: category.name,
        iconCodePoint: category.iconCodePoint,
        colorValue: category.colorValue,
        budgetTarget: category.budgetTarget,
        spent: categorySpent,
      ),
    );
  }

  return BudgetSummary(
    totalTarget: totalTarget,
    totalSpent: totalSpent,
    breakdown: breakdown,
  );
});
