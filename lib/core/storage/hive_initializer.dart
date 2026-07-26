import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';
import 'package:ceyiz_listem/features/products/data/models/product_model.dart';

/// Hive'ın uygulama başlangıcında tek bir yerden başlatılmasından
/// sorumlu yardımcı sınıf.
///
/// Bu sınıf Hive'ın initialize edilmesi, adapter'ların register
/// edilmesi ve box'ların açılmasından sorumludur. CRUD işlemleri
/// ilgili feature'ların repository katmanında yapılır.
class HiveInitializer {
  const HiveInitializer._();

  /// Hive'ı Flutter için başlatır, adapter'ları register eder ve
  /// gerekli box'ları açar.
  ///
  /// Uygulama başlangıcında (bootstrap aşamasında) bir kez çağrılmalıdır.
  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(ProductModelAdapter());

    await Hive.openBox<CategoryModel>(HiveBoxConstants.categoriesBox);
    await Hive.openBox<ProductModel>(HiveBoxConstants.productsBox);
    await Hive.openBox(HiveBoxConstants.appSettingsBox);
  }
}
