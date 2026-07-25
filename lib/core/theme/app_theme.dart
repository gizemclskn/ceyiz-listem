import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın Material 3 temasını oluşturan yardımcı sınıf.
///
/// Yalnızca [ThemeData] üretiminden sorumludur.
class AppTheme {
  const AppTheme._();

  /// Tasarım referansındaki imza köşe stili: karşılıklı köşeler
  /// yuvarlak, diğerleri keskin.
  static const BorderRadius signatureRadius = BorderRadius.only(
    topLeft: Radius.circular(4),
    topRight: Radius.circular(18),
    bottomLeft: Radius.circular(18),
    bottomRight: Radius.circular(4),
  );

  static ThemeData get lightTheme {
    final textTheme = TextTheme(
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 32,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      titleMedium: GoogleFonts.fraunces(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        color: AppColors.inkSoft,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        color: AppColors.inkSoft,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        color: AppColors.label,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.inkSoft,
      ),
    );

    const colorScheme = ColorScheme.light(
      primary: AppColors.terracottaDark,
      onPrimary: Colors.white,
      secondary: AppColors.terracotta,
      onSecondary: Colors.white,
      surface: AppColors.card,
      onSurface: AppColors.inkSoft,
      error: AppColors.dangerText,
      onError: Colors.white,
      outline: AppColors.border,
      outlineVariant: AppColors.borderStrong,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border, width: 0.5),
          borderRadius: signatureRadius,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.cream,
          shape: const RoundedRectangleBorder(
            borderRadius: signatureRadius,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: signatureRadius,
        ),
      ),
    );
  }
}