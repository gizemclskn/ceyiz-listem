import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/app/app.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/services/ads/usage_tracker.dart';
import 'package:ceyiz_listem/core/storage/hive_initializer.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';
import 'package:ceyiz_listem/features/categories/data/repository/category_seed_service.dart';
import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveInitializer.init();

  const categorySeedService = CategorySeedService(
    CategoryRepository(),
    ProductRepository(),
  );

  await categorySeedService.seedIfNeeded();

  UsageTracker.instance.start();

  runApp(const ProviderScope(child: CeyizApp()));

  // İzin formu ve reklam SDK'sı ilk kareden sonra başlar: izin penceresi
  // ekranda bir görünüm varken gösterilebilir ve açılışı geciktirmez.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(AdService.initialize());
  });
}
