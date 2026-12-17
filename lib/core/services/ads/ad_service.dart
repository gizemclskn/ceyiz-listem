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
  ///
  /// Kullanıcı izni sonradan geri çekerse tekrar `false` olur; dinleyenler
  /// (ör. banner) elindeki reklamı temizlemelidir.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool _initializing = false;

  /// `MobileAds.initialize()` süreç başına yalnızca bir kez çağrılır; izin
  /// geri çekilip tekrar verilse bile yeniden başlatılmaz.
  static bool _sdkInitialized = false;

  /// Her "reklamları kapat" işleminde artar. Kapatma anında devam eden
  /// reklam yüklemeleri, tamamlandıklarında bu sayıyı karşılaştırıp
  /// eskimişse reklamı atar.
  static int _epoch = 0;

  /// İzin senkronizasyonlarını sıraya koyar (çakışan çağrıları önler).
  static Future<void> _syncQueue = Future<void>.value();

  /// Ödüllü reklam yüklemesinin en uzun bekleme süresi. Bağlantı yokken
  /// ürün/kategori ekleme akışı bu süreden fazla takılmasın diye.
  static const Duration _rewardedLoadTimeout = Duration(seconds: 8);

  static void _log(String message) {
    if (kDebugMode) debugPrint('[AdService] $message');
  }

  /// İzin akışını çalıştırır, izin varsa reklam SDK'sını başlatır.
  ///
  /// `runApp`'tan SONRA (ilk karede) çağrılmalıdır; izin formu ekranda bir
  /// görünüm hiyerarşisi varken gösterilir. Hata fırlatmaz.
  static Future<void> initialize() async {
    if (_initializing || adsReady.value) return;
    _initializing = true;
    try {
      await ConsentService.gatherConsent();
      await _syncWithConsent();
    } catch (e) {
      _log('başlatılamadı: $e');
    } finally {
      _initializing = false;
    }
  }

  /// Kullanıcı "Reklam tercihleri" formunu kapattıktan sonra çağrılır.
  ///
  /// Eldeki banner, geçiş ve ödüllü reklamlar eski tercihlerle yüklenmiş
  /// olabileceğinden önce hepsi atılır; ardından UMP'ye göre reklam isteği
  /// yapılabiliyorsa yeniden yüklenir. Kişiselleştirme kararı burada
  /// verilmez; Google SDK güncel rıza tercihlerini kendisi okur.
  static Future<void> refreshAfterConsentChange() async {
    try {
      await _enqueue(() async {
        _disableAds();
        await _syncWithConsentNow();
      });
    } catch (e) {
      _log('yenilenemedi: $e');
    }
  }

  /// Güncel rıza durumunu okuyup reklam sistemini ona göre açar/kapatır.
  static Future<void> _syncWithConsent() => _enqueue(_syncWithConsentNow);

  static Future<void> _enqueue(Future<void> Function() action) {
    final next = _syncQueue.then((_) => action());
    _syncQueue = next.catchError((Object _) {});
    return next;
  }

  static Future<void> _syncWithConsentNow() async {
    if (await ConsentService.canRequestAds()) {
      await _enableAds();
    } else {
      _disableAds();
    }
  }

  static Future<void> _enableAds() async {
    if (adsReady.value) return;

    if (!_sdkInitialized) {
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
      _sdkInitialized = true;
    }

    adsReady.value = true;
    unawaited(_preloadRewardedAd());
    unawaited(_preloadInterstitialAd());
  }

  /// Reklamları kapatır: yeni yüklemeyi engeller, hazırda bekleyen ödüllü ve
  /// geçiş reklamlarını atar. Banner, [adsReady] dinleyicisi üzerinden
  /// kendini temizler.
  static void _disableAds() {
    _epoch++;
    _disposeCachedAds();
    if (adsReady.value) {
      adsReady.value = false;
      _log('reklamlar kapatıldı.');
    }
  }

  static void _disposeCachedAds() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  /// Şu an reklam yüklemek güvenli mi?
  ///
  /// Hem uygulama içi durum ([adsReady]) hem de UMP'nin güncel
  /// `canRequestAds()` sonucu true olmalıdır. UMP artık izin vermiyorsa
  /// (ör. kullanıcı tercihi değiştirdi) reklamlar da hemen kapatılır.
  /// Banner dahil tüm reklam yükleme noktaları yüklemeden önce bunu çağırır.
  static Future<bool> canLoadAds() async {
    if (!adsReady.value) return false;
    final epoch = _epoch;
    if (!await ConsentService.canRequestAds()) {
      _disableAds();
      return false;
    }
    return _isCurrent(epoch);
  }

  /// [epoch] hâlâ geçerli mi (arada reklamlar kapatılmadı mı)?
  static bool _isCurrent(int epoch) => adsReady.value && epoch == _epoch;

  /// Reklam servisiyle ilgili kaynakları serbest bırakır.
  static Future<void> dispose() async {
    _disposeCachedAds();
  }

  // ==================== Ödüllü reklam (ürün ekleme) ====================

  static Future<void> _preloadRewardedAd() async {
    final epoch = _epoch;
    if (!await canLoadAds() || !_isCurrent(epoch)) return;

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!_isCurrent(epoch)) {
            ad.dispose();
            return;
          }
          _rewardedAd?.dispose();
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _log('ödüllü reklam yüklenemedi: ${error.code} ${error.message}');
        },
      ),
    );
  }

  static Future<RewardedAd?> _loadRewardedAdOnce() async {
    final epoch = _epoch;
    if (!await canLoadAds() || !_isCurrent(epoch)) return null;

    final completer = Completer<RewardedAd?>();
    // Bağlantı yokken/yanıt gecikirse akış takılmasın: süre dolunca null.
    final timer = Timer(_rewardedLoadTimeout, () {
      if (!completer.isCompleted) completer.complete(null);
    });

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          // Süre dolmuş veya arada reklamlar kapatılmışsa reklam atılır.
          if (completer.isCompleted || !_isCurrent(epoch)) {
            ad.dispose();
            if (!completer.isCompleted) completer.complete(null);
            return;
          }
          completer.complete(ad);
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );

    final ad = await completer.future;
    timer.cancel();
    return ad;
  }

  /// Ürün ekleme akışında ödüllü reklamı göstermeyi dener.
  ///
  /// Önceden yüklenmiş bir reklam varsa onu kullanır; yoksa en fazla
  /// 2 kez yükleme dener. İki deneme de başarısız olursa Future hemen
  /// tamamlanır (kullanıcı reklam izlemeden geçirilir — ücretsiz geçiş).
  /// Reklam gösterilebilirse, kapatılana kadar (izlense de izlenmese
  /// de) Future tamamlanmaz.
  static Future<bool> showRewardedForProductAdd() => _showRewardedAd();

  /// Yeni koleksiyon (kategori) için, kullanıcı onay verdikten SONRA
  /// ödüllü reklamı gösterir.
  ///
  /// Ödül yeni koleksiyonun oluşturulmasıdır. `false` yalnızca reklam
  /// gösterildiği halde ödül kazanılmadan kapatıldığında döner. Reklam
  /// yüklenemez veya gösterilemezse kullanıcı engellenmez (`true`).
  static Future<bool> showRewardedForCategoryAdd() => _showRewardedAd();

  static Future<bool> _showRewardedAd() async {
    // İzin yoksa / reklam hazır değilse kullanıcı reklamsız geçirilir.
    if (!adsReady.value) return true;

    RewardedAd? ad = _rewardedAd;
    _rewardedAd = null;

    var attempts = 0;
    while (ad == null && attempts < 2) {
      attempts++;
      ad = await _loadRewardedAdOnce();
    }

    if (ad == null) {
      // 2 deneme de başarısız → ücretsiz geçiş.
      return true;
    }

    // Beklerken izin geri çekildiyse reklam gösterilmez.
    if (!adsReady.value) {
      ad.dispose();
      return true;
    }

    var earnedReward = false;
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        unawaited(_preloadRewardedAd());
        if (!completer.isCompleted) completer.complete(earnedReward);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        unawaited(_preloadRewardedAd());
        if (!completer.isCompleted) completer.complete(true);
      },
    );

    await ad.show(onUserEarnedReward: (ad, reward) => earnedReward = true);
    return completer.future;
  }

  // ============ Geçiş reklamı (kategori girişi / kullanım süresi) ============

  static Future<void> _preloadInterstitialAd() async {
    final epoch = _epoch;
    if (!await canLoadAds() || !_isCurrent(epoch)) return;

    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!_isCurrent(epoch)) {
            ad.dispose();
            return;
          }
          _interstitialAd?.dispose();
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _log('geçiş reklamı yüklenemedi: ${error.code} ${error.message}');
        },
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
      unawaited(_preloadInterstitialAd());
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
        unawaited(_preloadInterstitialAd());
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        unawaited(_preloadInterstitialAd());
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show();
    return completer.future;
  }
}
