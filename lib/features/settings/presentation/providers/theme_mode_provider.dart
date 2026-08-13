import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:ceyiz_listem/core/constants/hive_box_constants.dart';

/// Karanlık mod tercihini [HiveBoxConstants.appSettingsBox] içinde
/// kalıcı olarak saklayan [StateNotifier].
///
/// `appSettingsBox`, [HiveInitializer.init] tarafından bootstrap
/// aşamasında zaten açıldığı için burada senkron olarak okunabilir.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._box) : super(_readInitial(_box));

  static const _isDarkModeKey = 'isDarkMode';

  final Box _box;

  static ThemeMode _readInitial(Box box) {
    final isDark = box.get(_isDarkModeKey, defaultValue: false) as bool;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  /// Karanlık modu açar/kapatır ve tercihi kalıcı olarak saklar.
  Future<void> setDarkMode(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    await _box.put(_isDarkModeKey, isDark);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  final box = Hive.box(HiveBoxConstants.appSettingsBox);
  return ThemeModeNotifier(box);
});
