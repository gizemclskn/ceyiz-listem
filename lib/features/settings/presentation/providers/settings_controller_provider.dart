import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/budget/presentation/providers/total_budget_provider.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_seed_service.dart';
import 'package:ceyiz_listem/features/categories/presentation/providers/category_state_notifier.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';
import 'package:ceyiz_listem/features/products/presentation/providers/product_state_notifier.dart';

/// Ayarlar ekranındaki veri işlemlerini (ör. tüm verileri sıfırlama)
/// yürütür.
///
/// Not: [HiveBoxConstants.budgetBox] şu an [HiveInitializer] tarafından
/// açılmıyor ve kategori bazlı bütçe hedefleri [CategoryModel.budgetTarget]
/// alanında tutuluyor; bu yüzden kategoriler sıfırlanınca kategori
/// hedefleri de otomatik olarak sıfırlanmış olur. Kullanıcının elle
/// girdiği toplam bütçe ise ayrıca [totalBudgetProvider] üzerinden
/// [HiveBoxConstants.appSettingsBox] içinde tutulduğundan, tutarlı
/// kalması için resetAllData() içinde ayrıca temizleniyor.
class SettingsController {
  const SettingsController(this._ref);

  final Ref _ref;

  /// Tüm kategorileri, ürünleri ve kullanıcının girdiği toplam bütçeyi
  /// kalıcı olarak siler, ardından varsayılan kategorileri yeniden
  /// tohumlar (bkz. [CategorySeedService]).
  Future<void> resetAllData() async {
    await Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox).clear();
    await Hive.box<ProductModel>(HiveBoxConstants.productsBox).clear();
    await _ref.read(totalBudgetProvider.notifier).setTotalBudget(null);

    const seedService = CategorySeedService(
      CategoryRepository(),
      ProductRepository(),
    );
    await seedService.reseed();

    _ref.invalidate(categoryStateNotifierProvider);
    _ref.invalidate(productStateNotifierProvider);
  }
}

final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref);
});
