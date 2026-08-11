import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın ana sekmeleri (Ana sayfa, Koleksiyon, Bütçe) arasında
/// gezinmeyi sağlayan ortak alt navigasyon çubuğu.
///
/// [AppShell] içinde tek bir örnek olarak yaşar ve seçili index'i /
/// sekme değiştirme davranışını [navigationShell] üzerinden alır.
/// Ayarlar sekmesi (index 3) henüz bir StatefulShellBranch'e sahip değil
/// (bkz. Sprint 7); bu yüzden branch geçişi yerine bilgilendirme
/// snackbar'ı gösterir.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: navigationShell.currentIndex,
      backgroundColor: AppColors.card,
      selectedItemColor: AppColors.terracottaDark,
      unselectedItemColor: AppColors.label,
      type: BottomNavigationBarType.fixed,
      onTap: (index) => _onTap(context, index),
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

  void _onTap(BuildContext context, int index) {
    if (index == 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ayarlar yakında eklenecek.')),
      );
      return;
    }

    // initialLocation: true -> sekmenin kök rotasına döner (ör. ürün
    // ekranındayken Koleksiyon'a tekrar basınca kategori listesine döner).
    // Zaten seçili olmayan bir sekmeye geçişte ise branch'in kaldığı
    // yerdeki state korunur.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
