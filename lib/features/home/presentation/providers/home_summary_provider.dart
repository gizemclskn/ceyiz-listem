import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/budget/presentation/providers/budget_summary_provider.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Ana sayfada gösterilecek tek bakışlık özet.
///
/// Bütçe hesaplaması [budgetSummaryProvider]'dan devralınır; burada
/// tekrar hesaplanmaz. Bu dosya yalnızca ürün/koleksiyon ilerlemesini
/// ekler ve ikisini tek bir modelde birleştirir.
class HomeSummary {
  const HomeSummary({
    required this.remainingBudget,
    required this.isOverBudget,
    required this.totalProductCount,
    required this.purchasedProductCount,
    required this.overallProgress,
    required this.collectionProgress,
  });

  /// Bütçe hedefi girilmişse kalan tutar (kuruş). Hiç hedef
  /// girilmemişse null — UI bu durumda "hedef girilmedi" gösterir.
  final int? remainingBudget;

  /// [remainingBudget] negatifse true (bütçe aşılmış).
  final bool isOverBudget;

  final int totalProductCount;
  final int purchasedProductCount;

  /// Eksik (henüz alınmamış) ürün sayısı.
  int get missingProductCount => totalProductCount - purchasedProductCount;

  /// 0.0-1.0 arası genel tamamlanma oranı. Hiç ürün yoksa 0.
  final double overallProgress;

  /// Koleksiyon (kategori) bazında ilerleme, kategori sırasına göre.
  final List<CollectionProgress> collectionProgress;
}

/// Tek bir koleksiyonun (kategorinin) ürün ilerlemesi.
class CollectionProgress {
  const CollectionProgress({
    required this.categoryId,
    required this.categoryName,
    required this.iconCodePoint,
    required this.colorValue,
    required this.totalCount,
    required this.purchasedCount,
  });

  final String categoryId;
  final String categoryName;
  final int iconCodePoint;
  final int colorValue;
  final int totalCount;
  final int purchasedCount;

  /// 0.0-1.0 arası ilerleme. Kategoride hiç ürün yoksa 0.
  double get progress => totalCount == 0 ? 0.0 : purchasedCount / totalCount;
}

final homeSummaryProvider = Provider<HomeSummary>((ref) {
  final categories = ref.watch(categoryStateNotifierProvider);
  final products = ref.watch(productStateNotifierProvider);
  final budgetSummary = ref.watch(budgetSummaryProvider);

  final remainingBudget = budgetSummary.totalTarget == null
      ? null
      : budgetSummary.totalTarget! - budgetSummary.totalSpent;

  final totalProductCount = products.length;
  final purchasedProductCount = products
      .where((product) => product.isPurchased)
      .length;

  final overallProgress = totalProductCount == 0
      ? 0.0
      : purchasedProductCount / totalProductCount;

  final collectionProgress = [
    for (final category in categories)
      CollectionProgress(
        categoryId: category.id,
        categoryName: category.name,
        iconCodePoint: category.iconCodePoint,
        colorValue: category.colorValue,
        totalCount: products
            .where((product) => product.categoryId == category.id)
            .length,
        purchasedCount: products
            .where(
              (product) =>
                  product.categoryId == category.id && product.isPurchased,
            )
            .length,
      ),
  ];

  return HomeSummary(
    remainingBudget: remainingBudget,
    isOverBudget: remainingBudget != null && remainingBudget < 0,
    totalProductCount: totalProductCount,
    purchasedProductCount: purchasedProductCount,
    overallProgress: overallProgress,
    collectionProgress: collectionProgress,
  );
});
