import 'package:flutter/material.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın Material 3 temasını oluşturan yardımcı sınıf.
///
/// Yalnızca [ThemeData] üretiminden sorumludur.
class AppTheme {
  const AppTheme._();

  /// Uygulamanın açık (light) temasını döndürür.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.seed,
      ),
    );
  }
}