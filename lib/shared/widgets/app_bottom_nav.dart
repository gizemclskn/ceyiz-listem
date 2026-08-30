import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_service.dart';
import 'package:ceyiz_listem/core/theme/app_colors.dart';

/// Uygulamanın ana sekmeleri (Ana sayfa, Koleksiyon, Bütçe, Ayarlar)
/// arasında gezinmeyi sağlayan ortak alt navigasyon çubuğu.
///
/// [AppShell] içinde tek bir örnek olarak yaşar ve seçili index'i /
/// sekme değiştirme davranışını [navigationShell] üzerinden alır.
/// Ayarlar artık kendi StatefulShellBranch'ine sahip (bkz. Sprint 7);
/// bilgilendirme snackbar'ı kaldırıldı.
///
/// `StatefulShellRoute.indexedStack` mimarisinde sekme değişimi bir
/// Navigator pop'u SAYILMAZ (ekranlar sadece gizlenir, state'leri
/// korunur) — bu yüzden geri tuşuyla yakalanan interstitial kontrolü
/// (bkz. ProductScreen) sekme değişiminde tetiklenmez. Bu nedenle aynı
/// kontrol burada, her sekme dokunuşundan önce de yapılır.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BottomNavigationBar(
      currentIndex: navigationShell.currentIndex,
      backgroundColor: colors.card,
      selectedItemColor: colors.terracottaDark,
      unselectedItemColor: colors.label,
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

  Future<void> _onTap(BuildContext context, int index) async {
    // Sekme değişmeden önce, bekleyen bir kategori-girişi veya
    // kullanım-süresi eşiği varsa interstitial denenir (cooldown
    // uygun değilse veya reklam hazır değilse sessizce atlanır ve
    // sayaç sıfırlanmaz — bir sonraki uygun noktada tekrar denenir).
    final dueToCategory = AdCounters.instance.hasCategoryPending;
    final dueToUsage = AdCounters.instance.hasUsagePending;
    if (dueToCategory || dueToUsage) {
      await AdService.tryShowInterstitial(
        dueToCategoryThreshold: dueToCategory,
        dueToUsageThreshold: dueToUsage,
      );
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
