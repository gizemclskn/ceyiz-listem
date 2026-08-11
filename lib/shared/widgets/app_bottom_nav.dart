import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın ana sekmeleri (Ana sayfa, Koleksiyon, Bütçe) arasında
/// gezinmeyi sağlayan ortak alt navigasyon çubuğu.
///
/// Bu ekranlarda (HomePage, CategoryScreen, BudgetScreen) kullanılır.
/// Ayarlar ekranı henüz oluşturulmadığı için yer tutucu bir bildirim
/// gösterir. İleride tüm sekmeler ortak bir StatefulShellRoute altında
/// birleştirilebilir.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  /// Şu anda seçili olan sekmenin index'i (0: Ana sayfa, 1: Koleksiyon,
  /// 2: Bütçe, 3: Ayarlar).
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: AppColors.card,
      selectedItemColor: AppColors.terracottaDark,
      unselectedItemColor: AppColors.label,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == currentIndex) return;
        switch (index) {
          case 0:
            context.go('/');
          case 1:
            context.go('/categories');
          case 2:
            context.go('/budget');
          case 3:
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ayarlar yakında eklenecek.')),
            );
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Ana sayfa',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Koleksiyon',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Bütçe',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          label: 'Ayarlar',
        ),
      ],
    );
  }
}
