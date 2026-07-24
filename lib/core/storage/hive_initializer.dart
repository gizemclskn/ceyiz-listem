import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/features/categories/data/models/category_model.dart';

class HiveInitializer {
  const HiveInitializer._();

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(CategoryModelAdapter());
  }
}