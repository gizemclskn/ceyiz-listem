import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/shared/widgets/app_bottom_nav.dart';
import 'package:ceyiz_listem/shared/widgets/banner_ad_widget.dart';

/// [StatefulShellRoute.indexedStack] tarafından her branch geçişinde
/// yeniden kullanılan kök widget.
///
/// [navigationShell], seçili branch'in body'sini sağlar ve
/// [AppBottomNav]'a mevcut index'i / sekme değiştirme davranışını verir.
/// Ekranlar artık kendi Scaffold'larında ayrı ayrı AppBottomNav
/// örneklemez — bottom nav tek bir yerde, burada yaşar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Bir kaydırmanın sekme değiştirmesi için gereken minimum hız
  /// (mantıksal piksel / saniye). Düşük tutulursa dikey kaydırmalarla
  /// karışabilir, bu yüzden yalnızca belirgin, hızlı kaydırmalarda tetiklenir.
  static const double _swipeVelocityThreshold = 200.0;

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < _swipeVelocityThreshold) return;

    final branchCount = navigationShell.route.branches.length;
    final currentIndex = navigationShell.currentIndex;

    int? targetIndex;
    if (velocity < 0 && currentIndex < branchCount - 1) {
      // Sola kaydırma -> bir sonraki sekme
      targetIndex = currentIndex + 1;
    } else if (velocity > 0 && currentIndex > 0) {
      // Sağa kaydırma -> bir önceki sekme
      targetIndex = currentIndex - 1;
    }

    if (targetIndex != null) {
      navigationShell.goBranch(targetIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              // translucent: içerik (liste, kart vb.) kendi jestlerini
              // (tap, scroll) kaybetmeden bu dinleyici de çalışır.
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: _handleHorizontalDragEnd,
              child: navigationShell,
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(navigationShell: navigationShell),
    );
  }
}
