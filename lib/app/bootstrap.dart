import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/app/app.dart';
import 'package:ceyiz_listem/core/storage/hive_initializer.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveInitializer.init();

  runApp(
    const ProviderScope(
      child: CeyizApp(),
    ),
  );
}