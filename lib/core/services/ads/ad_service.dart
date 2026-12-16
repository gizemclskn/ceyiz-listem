import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:ceyiz_listem/core/services/ads/ad_counters.dart';
import 'package:ceyiz_listem/core/services/ads/ad_unit_ids.dart';
import 'package:ceyiz_listem/core/services/ads/consent_service.dart';

/// Uygulamanın reklam işlemlerinin tek merkezden yönetileceği servis.
class AdService {
  const AdService._();

  // Ad unit ID'leri artık tek yerden (AdUnitIds) yönetiliyor.
  // Platforma ve build moduna göre (debug = test ID) çözülür.
  static String get _rewardedAdUnitId => AdUnitIds.rewarded;
  static String get _interstitialAdUnitId => AdUnitIds.interstitial;

  static RewardedAd? _rewardedAd;
  static InterstitialAd? _interstitialAd;

  /// Reklam isteği yapılabilir hale geldi mi? İzin akışı tamamlanıp SDK
  /// başlatılana kadar `false`'tur; banner ve diğer reklam kodları buna
  /// bakar. İzin verilmezse `false` kalır ve hiç reklam isteği yapılmaz.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool _initializing = false;

  /// İzin akışını çalıştırır, izin varsa reklam SDK'sını başlatır.
  ///
  /// `runApp`'tan SONRA (ilk karede) çağrılmalıdır; izin formu ekranda bir
  /// görünüm hiyerarşisi varken gösterilir. Hata fırlatmaz.
  static Future<void> initialize() async {
    if (_initializing || adsReady.value) return;
    _initializing = true;
    try {
      await ConsentService.gatherConsent();
      await _startSdkIfAllowed();
    } catch (e) {
      if (kDebugMode) debugPrint('[AdService] başlatılamadı: $e');
    } finally {
      _initializing = false;
    }
  }

  /// Kullanıcı "Reklam tercihleri" formunu kapattıktan sonra çağrılır;
  /// izin yeni verildiyse reklamları başlatır.
  static Future<void> refreshAfterConsentChange() async {
    try {
      await _startSdkIfAllowed();
    } catch (e) {
      if (kDebugMode) debugPrint('[AdService] yenilenemedi: $e');
    }
  }

  static Future<void> _startSdkIfAllowed() async {
    if (adsReady.value) return;
    if (!await ConsentService.canRequestAds()) return;

    // Yetişkin kitle: çocuk/genç yaş işlemi uygulanmaz (eski
    // tagForChildDirectedTreatment ve tagForUnderAgeOfConsent kullanımdan
    // kalktı), içerik derecesi en fazla PG.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        ageRestrictedTreatment: AgeRestrictedTreatment.unspecified,
        maxAdContentRating: MaxAdContentRating.pg,
      ),
    );
    await MobileAds.instance.initialize();
    adsReady.value = true;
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
    // İzin yoksa / reklam hazır değilse kullanıcı reklamsız geçirilir.
    if (!adsReady.value) return;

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
    if (!adsReady.value) return false;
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
