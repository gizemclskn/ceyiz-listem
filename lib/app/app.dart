import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/router/app_router.dart';
import 'package:ceyiz_listem/core/theme/app_theme.dart';

class CeyizApp extends StatelessWidget {
  const CeyizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Çeyiz Listem',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}