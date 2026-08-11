import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ceyiz_listem/shared/widgets/app_bottom_nav.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(navigationShell: navigationShell),
    );
  }
}
