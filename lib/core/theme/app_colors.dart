import 'package:flutter/material.dart';

/// Uygulama genelinde kullanılan renk seti.
///
/// Bir [ThemeExtension] olarak tanımlanır ki [AppTheme.lightTheme] ve
/// [AppTheme.darkTheme] farklı renk setleri sağlayabilsin. Değerler artık
/// `AppColors.xxx` şeklinde statik değil; widget'lar içinde
/// `context.colors.xxx` üzerinden okunur (bkz. [AppColorsContext]).
///
/// Açık tema değerleri onaylanmış tasarım referansından (Çeyiz Listem
/// tasarım galerisi) alınmıştır. Karanlık tema değerleri henüz bir
/// tasarım onayına dayanmıyor; açık temadaki ton ilişkileri korunarak
/// türetilmiştir — nihai tasarım onayı alınınca güncellenmelidir.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.cream,
    required this.card,
    required this.border,
    required this.borderStrong,
    required this.terracotta,
    required this.terracottaDark,
    required this.ink,
    required this.inkSoft,
    required this.label,
    required this.iconBg,
    required this.successBg,
    required this.successText,
    required this.warnBg,
    required this.warnText,
    required this.dangerBg,
    required this.dangerText,
  });

  final Color cream;
  final Color card;
  final Color border;
  final Color borderStrong;
  final Color terracotta;
  final Color terracottaDark;
  final Color ink;
  final Color inkSoft;
  final Color label;
  final Color iconBg;
  final Color successBg;
  final Color successText;
  final Color warnBg;
  final Color warnText;
  final Color dangerBg;
  final Color dangerText;

  static const light = AppColors(
    cream: Color(0xFFFDF4F7),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFF3D6E3),
    borderStrong: Color(0xFFEABED2),
    terracotta: Color(0xFFD4708F),
    terracottaDark: Color(0xFFB23D63),
    ink: Color(0xFF3F2430),
    inkSoft: Color(0xFF3A2530),
    label: Color(0xFFB06A87),
    iconBg: Color(0xFFFBE3ED),
    successBg: Color(0xFFE9F0DE),
    successText: Color(0xFF4C7A2E),
    warnBg: Color(0xFFFBE3ED),
    warnText: Color(0xFFB23D63),
    dangerBg: Color(0xFFFBD9E4),
    dangerText: Color(0xFFC23058),
  );

  static const dark = AppColors(
    cream: Color(0xFF201720),
    card: Color(0xFF2C1F29),
    border: Color(0xFF40303C),
    borderStrong: Color(0xFF52404C),
    terracotta: Color(0xFFDB88A2),
    terracottaDark: Color(0xFFE9A6BB),
    ink: Color(0xFFF6E9EE),
    inkSoft: Color(0xFFE4D2DB),
    label: Color(0xFFCB92AC),
    iconBg: Color(0xFF40303C),
    successBg: Color(0xFF2B3722),
    successText: Color(0xFFA3CC77),
    warnBg: Color(0xFF40303C),
    warnText: Color(0xFFE9A6BB),
    dangerBg: Color(0xFF47303A),
    dangerText: Color(0xFFF4A0B6),
  );

  @override
  AppColors copyWith({
    Color? cream,
    Color? card,
    Color? border,
    Color? borderStrong,
    Color? terracotta,
    Color? terracottaDark,
    Color? ink,
    Color? inkSoft,
    Color? label,
    Color? iconBg,
    Color? successBg,
    Color? successText,
    Color? warnBg,
    Color? warnText,
    Color? dangerBg,
    Color? dangerText,
  }) {
    return AppColors(
      cream: cream ?? this.cream,
      card: card ?? this.card,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      terracotta: terracotta ?? this.terracotta,
      terracottaDark: terracottaDark ?? this.terracottaDark,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      label: label ?? this.label,
      iconBg: iconBg ?? this.iconBg,
      successBg: successBg ?? this.successBg,
      successText: successText ?? this.successText,
      warnBg: warnBg ?? this.warnBg,
      warnText: warnText ?? this.warnText,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerText: dangerText ?? this.dangerText,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;

    return AppColors(
      cream: Color.lerp(cream, other.cream, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      terracottaDark: Color.lerp(terracottaDark, other.terracottaDark, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      label: Color.lerp(label, other.label, t)!,
      iconBg: Color.lerp(iconBg, other.iconBg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      warnBg: Color.lerp(warnBg, other.warnBg, t)!,
      warnText: Color.lerp(warnText, other.warnText, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
    );
  }
}

/// [BuildContext] üzerinden mevcut temanın [AppColors] uzantısına
/// kısa erişim sağlar: `context.colors.card` gibi.
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
