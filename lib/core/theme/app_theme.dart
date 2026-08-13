import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın Material 3 temalarını oluşturan yardımcı sınıf.
///
/// Yalnızca [ThemeData] üretiminden sorumludur. Açık ve karanlık tema,
/// aynı [_buildTheme] mantığına farklı [AppColors] setleri verilerek
/// üretilir; ikisi de o rengi widget ağacında [AppColors] uzantısı
/// olarak taşır (bkz. `context.colors`).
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

  static ThemeData get lightTheme =>
      _buildTheme(AppColors.light, Brightness.light);

  static ThemeData get darkTheme =>
      _buildTheme(AppColors.dark, Brightness.dark);

  static ThemeData _buildTheme(AppColors colors, Brightness brightness) {
    final textTheme = TextTheme(
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 32,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      titleMedium: GoogleFonts.fraunces(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: colors.ink,
      ),
      bodyLarge: GoogleFonts.inter(fontSize: 15, color: colors.inkSoft),
      bodyMedium: GoogleFonts.inter(fontSize: 13, color: colors.inkSoft),
      bodySmall: GoogleFonts.inter(fontSize: 12, color: colors.label),
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: colors.inkSoft,
      ),
      labelSmall: GoogleFonts.inter(fontSize: 11, color: colors.label),
    );

    final onAccent = brightness == Brightness.dark ? colors.ink : Colors.white;

    final colorScheme = brightness == Brightness.light
        ? ColorScheme.light(
            primary: colors.terracottaDark,
            onPrimary: onAccent,
            secondary: colors.terracotta,
            onSecondary: onAccent,
            surface: colors.card,
            onSurface: colors.inkSoft,
            error: colors.dangerText,
            onError: Colors.white,
            outline: colors.border,
            outlineVariant: colors.borderStrong,
          )
        : ColorScheme.dark(
            primary: colors.terracottaDark,
            onPrimary: onAccent,
            secondary: colors.terracotta,
            onSecondary: onAccent,
            surface: colors.card,
            onSurface: colors.inkSoft,
            error: colors.dangerText,
            onError: Colors.black,
            outline: colors.border,
            outlineVariant: colors.borderStrong,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.cream,
      textTheme: textTheme,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.cream,
        foregroundColor: colors.ink,
        elevation: 0,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.border, width: 0.5),
          borderRadius: signatureRadius,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.ink,
          foregroundColor: colors.cream,
          shape: const RoundedRectangleBorder(borderRadius: signatureRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.ink,
        foregroundColor: colors.cream,
        shape: const RoundedRectangleBorder(borderRadius: signatureRadius),
      ),
    );
  }
}
