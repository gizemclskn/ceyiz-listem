import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';

/// Uygulamanın reklam işlemlerinin tek merkezden yönetileceği servis.
class AdService {
  const AdService._();

  // TODO(yayın öncesi): Bunları AdMob panelinden alınan gerçek
  // (production) ad unit ID'leriyle değiştirin. Şu an Google'ın
  // resmi test ID'leri kullanılıyor.
  static const String _rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  static RewardedAd? _rewardedAd;
  static InterstitialAd? _interstitialAd;

  /// Reklam servisini başlatır. `bootstrap()` içinde, `runApp`'tan
  /// önce çağrılır.
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _preloadRewardedAd();
    _preloadInterstitialAd();
  }

  /// Reklam servisiyle ilgili kaynakları serbest bırakır.
  static Future<void> dispose() async {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  // ==================== Ödüllü reklam (ürün ekleme) ====================

  static void _preloadRewardedAd() {
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) => _rewardedAd = null,
      ),
    );
  }

  static Future<RewardedAd?> _loadRewardedAdOnce() {
    final completer = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future;
  }

  /// Ürün ekleme akışında ödüllü reklamı göstermeyi dener.
  ///
  /// Önceden yüklenmiş bir reklam varsa onu kullanır; yoksa en fazla
  /// 2 kez yükleme dener. İki deneme de başarısız olursa Future hemen
  /// tamamlanır (kullanıcı reklam izlemeden geçirilir — ücretsiz geçiş).
  /// Reklam gösterilebilirse, kapatılana kadar (izlense de izlenmese
  /// de) Future tamamlanmaz.
  static Future<void> showRewardedForProductAdd() => _showRewardedAd();

  /// Yeni koleksiyon (kategori) oluşturma akışında ödüllü reklamı
  /// göstermeyi dener. Davranış [showRewardedForProductAdd] ile
  /// aynıdır (2 deneme, başarısızsa ücretsiz geçiş); eşiksiz olarak
  /// her yeni koleksiyon oluşturmada çağrılmalıdır.
  static Future<void> showRewardedForCategoryAdd() => _showRewardedAd();

  static Future<void> _showRewardedAd() async {
    RewardedAd? ad = _rewardedAd;
    _rewardedAd = null;

    var attempts = 0;
    while (ad == null && attempts < 2) {
      attempts++;
      ad = await _loadRewardedAdOnce();
    }

    if (ad == null) {
      // 2 deneme de başarısız → ücretsiz geçiş.
      return;
    }

    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadRewardedAd();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _preloadRewardedAd();
        if (!completer.isCompleted) completer.complete();
      },
    );

    await ad.show(onUserEarnedReward: (ad, reward) {});
    return completer.future;
  }

  // ============ Geçiş reklamı (kategori girişi / kullanım süresi) ============

  static void _preloadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  /// Kategori geçişi ve/veya kümülatif kullanım süresi eşiğine
  /// ulaşıldığında, uygun bir doğal ara noktada (örn. bir ekrandan
  /// çıkarken) çağrılmalıdır.
  ///
  /// Cooldown aktifse veya reklam hazır değilse hiçbir şey göstermez
  /// ve `false` döner — bu durumda ilgili sayaç/bayrak SIFIRLANMAZ,
  /// bir sonraki uygun noktada tekrar denenir. Reklam gerçekten
  /// gösterilirse, yalnızca hangi kural(lar) tetiklediyse o
  /// sayaç/bayrak sıfırlanır.
  static Future<bool> tryShowInterstitial({
    required bool dueToCategoryThreshold,
    required bool dueToUsageThreshold,
  }) async {
    if (!dueToCategoryThreshold && !dueToUsageThreshold) return false;
    if (AdCounters.instance.isInterstitialCooldownActive) return false;

    final ad = _interstitialAd;
    if (ad == null) {
      _preloadInterstitialAd();
      return false;
    }
    _interstitialAd = null;

    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        AdCounters.instance.markInterstitialShownNow();
        if (dueToCategoryThreshold) {
          AdCounters.instance.resetCategoryEntryCount();
        }
        if (dueToUsageThreshold) {
          AdCounters.instance.clearUsagePending();
        }
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitialAd();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _preloadInterstitialAd();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show();
    return completer.future;
  }
}
