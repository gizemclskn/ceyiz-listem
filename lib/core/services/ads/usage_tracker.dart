import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';

/// Kullanıcının uygulamada aktif geçirdiği süreyi (arka planda geçen
/// süre hariç) takip eder ve 40 dakikalık kümülatif kullanım eşiğine
/// ulaşıldığında [AdCounters] üzerinde bir "bekleyen reklam" bayrağı
/// bırakır.
///
/// Reklamın gerçekten gösterilmesi bu sınıfın işi değildir — uygun bir
/// doğal ara noktada (örn. bir ekrandan çıkarken) `AdService.
/// tryShowInterstitial(dueToUsageThreshold: true, ...)` çağrısıyla
/// yapılmalıdır.
class UsageTracker with WidgetsBindingObserver {
  UsageTracker._();

  static final UsageTracker instance = UsageTracker._();

  static const _tickInterval = Duration(seconds: 30);

  Timer? _timer;

  /// Takibi başlatır. `bootstrap()` içinde, uygulama başlangıcında bir
  /// kez çağrılmalıdır.
  void start() {
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  /// Takibi durdurur ve gözlemciyi kaldırır. Normal uygulama akışında
  /// çağrılmasına gerek yoktur; test/temizlik amaçlıdır.
  void stop() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_tickInterval, (_) {
      AdCounters.instance.addUsageSeconds(_tickInterval.inSeconds);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama arka plana alındığında sayaç birikmeye devam etmesin
    // diye zamanlayıcıyı durduruyoruz; tekrar öne gelince kaldığı
    // yerden devam ediyor.
    if (state == AppLifecycleState.resumed) {
      _startTimer();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }
}
