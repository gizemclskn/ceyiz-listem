import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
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
/// açılmıyor ve bütçe hedefleri [CategoryModel.budgetTarget] alanında
/// tutuluyor; bu yüzden kategoriler sıfırlanınca bütçe hedefleri de
/// otomatik olarak sıfırlanmış olur.
class SettingsController {
  const SettingsController(this._ref);

  final Ref _ref;

  /// Tüm kategorileri ve ürünleri kalıcı olarak siler, ardından
  /// varsayılan kategorileri yeniden tohumlar (bkz. [CategorySeedService]).
  Future<void> resetAllData() async {
    await Hive.box<CategoryModel>(HiveBoxConstants.categoriesBox).clear();
    await Hive.box<ProductModel>(HiveBoxConstants.productsBox).clear();

    const seedService = CategorySeedService(
      CategoryRepository(),
      ProductRepository(),
    );
    await seedService.seedIfNeeded();

    _ref.invalidate(categoryStateNotifierProvider);
    _ref.invalidate(productStateNotifierProvider);
  }
}

final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref);
});
