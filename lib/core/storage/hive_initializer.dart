import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';
import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';

class HiveInitializer {
  const HiveInitializer._();

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(CategoryModelAdapter());

    await Hive.openBox<CategoryModel>(
      HiveBoxConstants.categoriesBox,
    );
  }
}